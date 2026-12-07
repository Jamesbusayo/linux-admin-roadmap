# Lab 01: Filesystem and Permissions

Environment: CentOS Stream 9 on VirtualBox. All commands run as a user with `sudo` rights (on CentOS, a member of the `wheel` group).

Tests use `sudo -u <user>` to act as each user, so no passwords are needed for the lab accounts.

<!-- For each "Output" block below: run the commands and paste your real terminal output. -->

---

## Part 1: Filesystem layout and links

Look at the main system directories and who owns them.

```bash
ls -ld /etc /var /home /opt /tmp /proc
df -h /
```

Output:

```
<!-- paste output -->
```

Note: `/tmp` shows `drwxrwxrwt`. The `t` is the sticky bit, which lets everyone create files there but stops users deleting each other's files. The shared directory later in this lab uses the same idea.

Compare hard links and symbolic links.

```bash
mkdir -p ~/lab01 && cd ~/lab01
echo "original content" > file.txt
ln file.txt hardlink.txt
ln -s file.txt symlink.txt
ls -li
rm file.txt
cat hardlink.txt
cat symlink.txt
```

Output:

```
<!-- paste output -->
```

Expected: `file.txt` and `hardlink.txt` share the same inode number. After deleting `file.txt`, the hard link still works because the data still has a name pointing to it. The symbolic link breaks, because it only stored the path.

---

## Part 2: Users and group

Create the team group, three team members and an auditor who is not in the team.

```bash
sudo groupadd app-support
for u in ada bola chidi; do
    sudo useradd -m -s /bin/bash -G app-support "$u"
done
sudo useradd -m -s /bin/bash auditor
getent group app-support
id auditor
```

Output:

```
<!-- paste output -->
```

---

## Part 3: Shared directory with setgid and sticky bit

```bash
sudo mkdir -p /srv/app-support
sudo chown root:app-support /srv/app-support
sudo chmod 3770 /srv/app-support
ls -ld /srv/app-support
```

Output:

```
<!-- paste output -->
```

Expected: `drwxrws--T`.

- `3` = setgid (2) + sticky bit (1)
- `770` = full access for owner and group, nothing for others
- `s` in the group position: new files inherit the `app-support` group
- `T` at the end: sticky bit set (capital because others have no execute permission)

CentOS also has SELinux enabled by default, a second layer of access control on top of standard permissions. It doesn't affect these tests, but you can see the SELinux label with:

```bash
getenforce
ls -Zd /srv/app-support
```

### Tests

```bash
# 1. A team member creates a file. Which group owns it?
sudo -u ada touch /srv/app-support/ada-notes.txt
ls -l /srv/app-support

# 2. Can another team member edit it?
sudo -u bola sh -c 'echo "edit by bola" >> /srv/app-support/ada-notes.txt'

# 3. Can another team member delete it? (should fail: sticky bit)
sudo -u bola rm /srv/app-support/ada-notes.txt

# 4. Can someone outside the team see inside? (should fail)
sudo -u auditor ls /srv/app-support
```

Output:

```
<!-- paste output -->
```

Expected:

1. The file's group is `app-support`, not `ada`, because of setgid.
2. **This may fail.** The file's permissions come from the creating user's umask. With a umask of `022`, new files are `rw-r--r--`, so the group can read but not write. If it failed for you, that's the problem Part 4 fixes. Note what you saw for the README.
3. `Operation not permitted`: the sticky bit stops users deleting files they don't own.
4. `Permission denied`.

---

## Part 4: Default ACL so the team can edit each other's files

A default ACL on the directory sets the permissions of new files, regardless of each user's umask.

```bash
sudo setfacl -d -m g::rwx /srv/app-support
getfacl /srv/app-support

sudo -u ada touch /srv/app-support/ada-plan.txt
ls -l /srv/app-support
sudo -u bola sh -c 'echo "edit by bola" >> /srv/app-support/ada-plan.txt'
cat /srv/app-support/ada-plan.txt
```

If `setfacl` is not found, install it with `sudo dnf install acl`.

Output:

```
<!-- paste output -->
```

Expected: the new file is `rw-rw----` and bola's edit succeeds. Files created before the ACL keep their old permissions.

---

## Part 5: Read-only log access for the auditor

The auditor needs to read `logs/` without being able to list or open anything else in `/srv/app-support`.

```bash
sudo mkdir /srv/app-support/logs
sudo chmod 3770 /srv/app-support/logs

# Execute only on the parent: lets the auditor pass through, but not list it
sudo setfacl -m u:auditor:x /srv/app-support

# Read access on logs/, and the same for files created in it later
sudo setfacl -m u:auditor:rx /srv/app-support/logs
sudo setfacl -d -m u:auditor:rx /srv/app-support/logs

getfacl /srv/app-support/logs
```

Output:

```
<!-- paste output -->
```

### Tests

```bash
# A team member writes a log
sudo -u ada sh -c 'echo "2026-12-07 10:15 service restarted" > /srv/app-support/logs/app.log'
getfacl /srv/app-support/logs/app.log

# 1. Auditor reads the log (should work)
sudo -u auditor cat /srv/app-support/logs/app.log

# 2. Auditor tries to change it (should fail)
sudo -u auditor sh -c 'echo "tampered" >> /srv/app-support/logs/app.log'

# 3. Auditor tries to list the parent directory (should fail)
sudo -u auditor ls /srv/app-support

# 4. Auditor lists logs/ (should work)
sudo -u auditor ls /srv/app-support/logs
```

Output:

```
<!-- paste output -->
```

Expected: 1 and 4 succeed, 2 and 3 are denied. In the `getfacl` output for `app.log`, the auditor entry shows `#effective:r--`: the ACL mask strips execute from regular files, so the auditor can only read.

---

## Part 6: Permissions audit script

[`scripts/audit-permissions.sh`](scripts/audit-permissions.sh) reports world-writable files, world-writable directories without the sticky bit, and setuid and setgid executables. These are standard checks in a Linux hardening review.

Plant two problems, then run the audit:

```bash
touch /tmp/risky-file && chmod 666 /tmp/risky-file
mkdir -p /tmp/risky-dir && chmod 777 /tmp/risky-dir

chmod +x scripts/audit-permissions.sh
sudo ./scripts/audit-permissions.sh -o audit-report.txt /
```

Output (trimmed if long):

```
<!-- paste output -->
```

Expected: both planted items appear. The setuid list includes legitimate system programs such as `passwd` and `sudo`, which need elevated rights to work. An audit isn't about removing them; it's about knowing what's there and spotting anything unexpected.

Clean up the planted files:

```bash
rm -rf /tmp/risky-file /tmp/risky-dir
```

---

## Cleanup (optional)

```bash
sudo rm -rf /srv/app-support ~/lab01
for u in ada bola chidi auditor; do sudo userdel -r "$u"; done
sudo groupdel app-support
```
