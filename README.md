# Tizen TV development and privacy research

Notes from investigating a Samsung UE55NU8009 (2018) running Tizen 4.0
(`T-KTM2DEUC`, firmware 1400.2). The repository covers two practical questions:

- How can ordinary, signed TV applications be built and what can they do?
- What does the firmware suggest about privacy-relevant services and consent?

The work is offline-first. Firmware and binaries are examined statically, and
observations made on a device are identified as such. Conclusions are kept
separate from hypotheses and from things the available evidence cannot show.

## Scope

This is a public research record, not a dump of working notes. It deliberately
does not contain:

- exploit code, privilege-escalation tooling, or actionable details of
  unresolved vulnerabilities;
- firmware images, extracted vendor binaries, or raw decompiler output;
- device identifiers, local network addresses, credentials, or signing material.

See [SECURITY.md](SECURITY.md) for how to report a security issue and
[CONTRIBUTING.md](CONTRIBUTING.md) for the publication rules.

## Contents

### Application development

- [Full-screen web apps](app-development/fullscreen-web-apps.md) — packaging,
  signing, installing, runtime constraints and system-app integration for
  Tizen 4.0 `.wgt` apps.
- [.NET UI apps](app-development/dotnet-ui-apps.md) — building and running a
  C# Tizen.NET application as a `.tpk` on this generation of TV.
- [Media and custom-home options](app-development/media-and-custom-home.md) —
  which experiences an app can provide and which belong to the platform.
- [Home-band replacement: what tiz0wn shows](app-development/home-band-alternatives.md) —
  why another project's Home-key takeover does not transfer to this TV, and
  which band-design lessons do.
- [Launcher/debloater projects: what vetro shows](app-development/vetro-assessment.md) —
  why the vetro launcher/debloater does not run on this TV, and which
  debloating and configuration patterns are worth borrowing.
- [CleanFrame for Tizen 4](app-development/cleanframe-tizen4/) — a reproducible
  patch and build script for adapting an existing open-source launcher-like app.
- [Local development configuration](app-development/local-configuration.md) —
  sharing TV addresses, SDK paths and signing-profile names across checkouts
  without committing them.

### Privacy research

- [Privacy overview](privacy/README.md)
- [Analytics and ACR services in the firmware](privacy/analytics-services.md)
- [Viewing-consent behavior](privacy/consent.md)
- [DNS query-log observation](privacy/network-observations.md)
- [Method, evidence and limits](privacy/method-and-limits.md)

## Device baseline

| Item | Value |
|---|---|
| TV | Samsung UE55NU8009, 2018 |
| OS | Tizen 4.0 |
| Firmware family | `T-KTM2DEUC` |
| Firmware examined | 1400.2 |

Development findings describe this device generation and SDK combination. Other
models and firmware versions may differ; verify the runtime and API versions
before applying the same configuration elsewhere.

## License

The text and scripts in this repository are available under the
[MIT License](LICENSE). The CleanFrame patch contains excerpts of CleanFrame,
which remain under its own MIT license; see
[LICENSE.CleanFrame](app-development/cleanframe-tizen4/LICENSE.CleanFrame).
