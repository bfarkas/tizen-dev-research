# Contributing

This repository is a curated public record. Before adding anything, check that
it belongs here rather than in private research notes.

## What is welcome

- Corrections and additions to app-development guidance that has been verified
  on a device.
- Privacy findings with a clear distinction between what was observed, what was
  inferred from static analysis, and what remains unknown.
- Redacted summaries, methodology and limitations that help others assess the
  conclusions.

## What must stay out

- Exploit code, payloads, privilege-escalation techniques, or instructions that
  make an unresolved vulnerability easier to reproduce.
- Technical details of a vulnerability before the vendor has been notified and
  a fix or disclosure date has been agreed.
- Firmware images, extracted proprietary binaries, signing certificates, tokens
  or credentials.
- MAC addresses, serial numbers, account details, LAN addresses, logs from a
  personal network, or screenshots containing any of those.
- Local absolute paths, usernames and private signing-profile names in examples.

Use placeholders such as `<tv-ip>` and `<profile>` in commands. Prefer writing
a public explanation from scratch over copying a private note and deleting
parts of it.

## Evidence

State the firmware version and whether a result was observed on a device or
derived from static analysis. Do not turn a shipped string, configuration entry
or possible code path into a claim about live behavior. If a conclusion depends
on something that was not tested, say so.
