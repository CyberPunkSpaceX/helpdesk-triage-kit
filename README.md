# Helpdesk Triage Kit

A web page for helpdesk staff. Tick the symptoms, follow the step-by-step guide, and generate a **read-only PowerShell diagnostic script** that writes a report to `C:\Temp` on the user's PC. Red flags go at the top of the report, so you can blame DNS with evidence.

![The Helpdesk Triage Kit: symptom picker on the left, step-by-step guide with a picture of a stuck print queue on the right](docs/img/app-screenshot.png)

## How-to guides

**[Read all 16 guides, with pictures, on GitHub → docs/how-to.md](docs/how-to.md)**

Every step from the app, plus diagrams for the steps that are easier to see than to read: a print queue held hostage by one job, Task Manager with the disk at 100%, the Win+P display modes, Device Manager's yellow triangle, the usual account-lockout suspects, and more. In the app you can also tick steps off, copy them as ticket notes and generate the matching script.

## What's in it

16 issue categories, each with a guide (with pictures for the trickiest steps) and a block of diagnostic checks:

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
docs/how-to.md, docs/img/              the guides with pictures, readable on GitHub (generated)
tools/export-docs.js                   regenerates docs/ from site/index.html
nginx.conf                             static server config + security headers
Dockerfile                             nginx-unprivileged image, port 8080
.github/workflows/build.yml            builds ghcr.io/cyberpunkspacex/helpdesk-triage-kit on every push to main
deploy/helpdesk-triage-kit-stack.yml   Docker Swarm stack, published on port 8091
```

## Editing

Everything lives in `site/index.html`. Each category is one entry in the `CATS` array: guide `steps`, `escalate` and `admin` notes, and a `ps` block of PowerShell.

The PowerShell sits inside JavaScript `String.raw` templates, so it must not contain backticks or `${`. Use `[Environment]::NewLine` instead of `` `n ``, and `$(...)` or `-f` formatting instead of `${var}`. The CI build checks for `${`.

Guide pictures are inline SVG in the `FIGS` object, keyed by category id and the exact step title. After changing guides or pictures, refresh the GitHub copy with `node tools/export-docs.js` (needs Playwright). It rewrites `docs/how-to.md` and `docs/img/*.svg`.

Run it locally by opening `site/index.html` in a browser, or:

```bash
docker build -t triagekit . && docker run --rm -p 8091:8080 triagekit
```

## Deploy (Docker Swarm)

The stack publishes port **8091**. Production pins the image by digest in its own copy of the stack file.

Merging to `main` builds `:latest` and `:sha-<short>`. On a swarm manager, from the folder holding the stack file:

```bash
docker stack deploy --with-registry-auth -c helpdesk-triage-kit-stack.yml triagekit
```

There is no state, so there is nothing to back up beyond this repo.
