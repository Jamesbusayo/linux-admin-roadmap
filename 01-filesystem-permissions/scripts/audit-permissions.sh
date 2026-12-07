#!/usr/bin/env bash
#
# audit-permissions.sh
# Reports risky file permissions under a directory:
#   - world-writable files
#   - world-writable directories without the sticky bit
#   - setuid and setgid executables
#
# Usage: sudo ./audit-permissions.sh [-o report_file] [path]
#   path         directory to scan (default: /)
#   -o FILE      also write the report to FILE
#
# Run as root for a complete result; unreadable directories are skipped.

set -uo pipefail

usage() {
    echo "Usage: $0 [-o report_file] [path]" >&2
    exit 1
}

report_file=""
while getopts ":o:h" opt; do
    case "$opt" in
        o) report_file="$OPTARG" ;;
        h) usage ;;
        *) usage ;;
    esac
done
shift $((OPTIND - 1))

target="${1:-/}"

if [[ ! -d "$target" ]]; then
    echo "Error: '$target' is not a directory" >&2
    exit 1
fi

if [[ $EUID -ne 0 ]]; then
    echo "Warning: not running as root. Some directories will be skipped." >&2
fi

# Pseudo and runtime filesystems that would add noise
prune=( -path /proc -o -path /sys -o -path /dev -o -path /run -o -path /snap )

# Runs find on the target, staying on one filesystem and skipping the paths above
scan() {
    find "$target" -xdev \( "${prune[@]}" \) -prune -o "$@" -print 2>/dev/null | sort
}

section() {
    local title="$1"
    shift
    local results
    results="$(scan "$@")"
    local count=0
    [[ -n "$results" ]] && count=$(printf '%s\n' "$results" | wc -l)
    echo
    echo "== $title ($count) =="
    if [[ $count -gt 0 ]]; then
        printf '%s\n' "$results" | while IFS= read -r path; do
            ls -ld -- "$path"
        done
    else
        echo "None found"
    fi
}

run_audit() {
    echo "Permissions audit"
    echo "Host:   $(hostname)"
    echo "Target: $target"
    echo "Date:   $(date '+%Y-%m-%d %H:%M:%S %Z')"

    section "World-writable files" -type f -perm -0002
    section "World-writable directories without sticky bit" -type d -perm -0002 ! -perm -1000
    section "Setuid files" -type f -perm -4000
    section "Setgid files" -type f -perm -2000
}

if [[ -n "$report_file" ]]; then
    run_audit | tee "$report_file"
    echo
    echo "Report saved to $report_file"
else
    run_audit
fi
