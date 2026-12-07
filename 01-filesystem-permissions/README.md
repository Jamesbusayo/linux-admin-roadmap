# 01: Filesystem and Permissions

## Scenario

A support team needs a shared working directory on a Linux server. The requirements:

- Team members can create and edit files in it. Nobody else can see inside.
- New files automatically belong to the team group, whoever creates them.
- Team members cannot delete each other's files.
- An auditor can read the team's logs but cannot change them or browse the rest of the directory.

I also wrote a script that audits a system for risky permissions: world-writable files, world-writable directories without the sticky bit, and setuid or setgid binaries.

## What I built

- An `app-support` group with three users and a separate `auditor` user
- `/srv/app-support`: mode `3770` (setgid plus sticky bit, no access for others), with a default ACL so group members can edit each other's files
- `/srv/app-support/logs`: readable by `auditor` through an ACL, without giving them access to the rest of the directory
- [`scripts/audit-permissions.sh`](scripts/audit-permissions.sh): a permissions audit report

Full steps and output: [lab.md](lab.md)

## Concepts covered

- Filesystem layout: `/etc`, `/var`, `/home`, `/opt`, `/tmp`, `/proc`
- Inodes, hard links and symbolic links
- Standard permissions, `chmod` (numeric and symbolic), `chown`, `chgrp`, `umask`
- Special permissions: setuid, setgid, sticky bit
- Access control lists: `getfacl`, `setfacl`, default ACLs and the ACL mask

## What I learned

<!--
Write 3 to 5 points in your own words. Prompts:
- What did setgid on a directory actually change, and how did you confirm it?
- Why did the auditor need execute permission on the parent directory?
- What surprised you about umask, or about how default ACLs interact with it?
-->

## What went wrong and how I fixed it

<!--
Be specific. One or two real problems is plenty. For example:
- A test that failed when you expected it to pass (or the reverse)
- What error you saw, what you checked, and what the fix was
-->
