# Helpdesk Triage Kit

A web page for helpdesk staff. Tick the symptoms, follow the step-by-step guide, and generate a **read-only PowerShell diagnostic script** that writes a report to `C:\Temp` on the user's PC. Red flags go at the top of the report, so you can blame DNS with evidence.

Live (homelab): https://triage.cyberpunkx.ca (LAN and NetBird only)

## What's in it

16 issue categories, each with a guide and a block of diagnostic checks:

| Group | Categories |
|---|---|
| The usual suspects | Printing, Web browsing, Network shares & mapped drives |
| Connectivity | Network / Wi-Fi / DNS, VPN |
| Microsoft 365 | Outlook & email, Teams audio & video, OneDrive & SharePoint sync, Office activation & sign-in |
| The machine itself | Slow PC, Disk space, Windows Update, Display & monitors, USB / Bluetooth / peripherals, App crashes & event logs |
| Identity | Login, lockout & domain |

## The generated script

- **Read-only.** It creates `C:\Temp` if missing and writes `HelpdeskReport_<PC>_<ticket>_<time>.txt`. It never restarts services, clears queues, changes settings or deletes anything. (Small extras: a battery report when "Slow PC" is picked, and Windows' Wi-Fi report when run elevated.)
- Runs as a **normal user**. Checks marked `-NeedsAdmin` are skipped without admin and noted in the report.
- Works in Windows PowerShell 5.1 and PowerShell 7.
- The download is a zip: `Helpdesk-Diagnostics.ps1`, `Run-Diagnostics.cmd` (double-click launcher using `-ExecutionPolicy Bypass`), and a README.

## Layout

```
site/index.html                        the whole app (HTML + CSS + JS, no build step)
nginx.conf                             static server config + security headers
Dockerfile                             nginx-unprivileged image, port 8080
.github/workflows/build.yml            builds ghcr.io/cyberpunkspacex/helpdesk-triage-kit on every push to main
deploy/helpdesk-triage-kit-stack.yml   Docker Swarm stack, published on port 8091
```

## Editing

Everything lives in `site/index.html`. Each category is one entry in the `CATS` array: guide `steps`, `escalate` and `admin` notes, and a `ps` block of PowerShell.

The PowerShell sits inside JavaScript `String.raw` templates, so it must not contain backticks or `${`. Use `[Environment]::NewLine` instead of `` `n ``, and `$(...)` or `-f` formatting instead of `${var}`. The CI build checks for `${`.

Run it locally by opening `site/index.html` in a browser, or:

```bash
docker build -t triagekit . && docker run --rm -p 8091:8080 triagekit
```

## Deploy (homelab swarm)

Port **8091** on the swarm (8089 is taken by another service on SWARM-01). NPM proxy host #22, NetBox service #50, ITFlow doc #8. Production pins the image by digest in `/home/claude/projects/helpdesk-triage-kit/helpdesk-triage-kit-stack.yml`.

Merging to `main` builds `:latest` and `:sha-<short>`. On SWARM-01:

```bash
cd /home/claude/projects/helpdesk-triage-kit
docker stack deploy --with-registry-auth -c helpdesk-triage-kit-stack.yml triagekit
```

There is no state, so there is nothing to back up beyond this repo.
