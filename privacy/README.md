# Privacy research

These notes examine privacy-relevant behavior of a Samsung UE55NU8009 running
Tizen 4.0 with firmware `T-KTM2DEUC` 1400.2. The aim is to describe what the
software is built to do, what was observed on the network, and where the
evidence stops.

## Summary

- The firmware contains several analytics and recognition services: ACR, a
  media-analytics service and an analytics relay. Their binaries reference
  Samsung-operated collection endpoints, and their service definitions show
  multiple ways they can be started.
- Media analytics contains an implemented viewing-consent check that stops
  collection and policy updates when the relevant consent value is cleared.
  This is a property of that component's code. It does not establish that every
  telemetry path is gated by the same setting in practice.
- In a DNS-log observation, the 1,000 most recent logged queries for the TV
  spanned 41 minutes. They included `osb.samsungqbe.com`, a host referenced by
  the media-analytics binary, but none matched the three ACR and relay hostnames
  checked. A lookup does not show which process made it or that data was sent.
  The TV was not yet in the targeted blocking group
  during that window, and the log could not show whether the services were
  running, whether other endpoints were used, or what any traffic contained.
- Packaged startup configuration is stronger evidence than an installation
  hint, but it still does not prove what is running on a particular TV at a
  particular time.

## Documents

1. [Analytics and ACR services in the firmware](analytics-services.md) — the
   services, their startup configuration and referenced endpoints.
2. [Viewing-consent behavior](consent.md) — what the media-analytics code does
   with the viewing-consent value, and what that does not prove.
3. [DNS query-log observation](network-observations.md) — what the resolver log
   showed and its limitations.
4. [Method, evidence and limits](method-and-limits.md) — how the conclusions
   were reached and how to read them.

## Scope

The firmware analysis is static and offline. Any device observations were made
on an owned TV with developer access and did not involve modifying system
files. No firmware images, extracted vendor binaries, packet contents, device
identifiers or local network details are published here.
