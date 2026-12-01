# Security policy

qrsalvage exists so that photos of QR codes, and what those codes contain, never leave the
device they are on. A weakness that breaks that promise is the most serious bug this project
can have.

## Supported versions

There are no release branches. Fixes go into `main`, which is also what the published site at
<https://shadesmaverick.github.io/qrsalvage/> is built from.

## Reporting a vulnerability

Please report privately through GitHub:
**[Report a vulnerability](https://github.com/ShadesMaverick/qrsalvage/security/advisories/new)**
(Security tab → *Report a vulnerability*). Do not open a public issue.

Never attach a real photograph or a decoded payload: install codes and Wi-Fi keys are secrets
of whoever owns the device. A synthetic case from `qrsalvage synth` or a description of the
input is enough.

## What counts

- Anything that sends an image, a decoded payload or derived data off the device — from the
  local server, the browser worker or the published site
- Code execution or memory exhaustion triggered by a crafted image
- The local server answering on anything other than `127.0.0.1`
- A dependency or runtime file that reaches the site without its pinned digest being checked

Findings in third-party packages belong upstream; a note here is still welcome if qrsalvage is
affected in a way worth a release of its own.

## What to expect

This is a one-person project. You get an answer within two weeks, and a fix or a clear
assessment as soon as it is understood. Credit in the advisory if you want it.
