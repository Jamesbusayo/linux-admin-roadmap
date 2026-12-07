# Linux Administration Roadmap

A hands-on record of building Linux administration skills, as a foundation for cloud and site reliability engineering.

I work in production application support at a commercial bank, where I handle incidents, root cause analysis and vulnerability remediation. This repository is where I build and document the system administration skills underneath that work. Each module has a working lab, the commands I ran with their real output, scripts, and notes on what went wrong and how I fixed it.

## Environment

- CentOS Stream 9 virtual machine on VirtualBox
- Learning source: Complete Linux Training Course to Get Your Dream IT Job 2026 (Udemy), plus man pages and official documentation
- Labs are my own scenarios, designed around problems I see in production support

## Progress

| # | Module | Status | Highlights |
|---|--------|--------|------------|
| 01 | [Filesystem and permissions](01-filesystem-permissions/) | In progress | Secure shared team directory with setgid, sticky bit and ACLs; permissions audit script |
| 02 | Users and access control | Planned | |
| 03 | Processes and services with systemd | Planned | |
| 04 | Networking fundamentals | Planned | |
| 05 | Storage | Planned | |
| 06 | Shell scripting | Planned | |
| 07 | Capstone on AWS | Planned | |

## Repository layout

Each module follows the same structure:

```
NN-module-name/
├── README.md     # what I built, what I learned, what went wrong
├── lab.md        # step-by-step commands with real output
└── scripts/      # scripts written for the module
```
