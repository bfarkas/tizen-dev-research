# Method, evidence and limits

## Offline analysis

The starting point is an official firmware image for `T-KTM2DEUC` 1400.2. The
image is unpacked locally and its contents are inspected without running the
TV's binaries on the analysis machine.

Evidence used in these notes includes:

- file and package catalogs from the unpacked image;
- systemd unit files, target links, D-Bus service definitions and policy files;
- shell scripts and configuration shipped in the image;
- printable strings in the relevant binaries;
- targeted disassembly and decompilation of the functions that handle consent
  and policy updates.

Static inspection can show what software and configuration exist. It can show
that a service is packaged to start at a particular target, or that a binary
contains a branch which disables collection. It cannot show that a condition
holds on a running TV.

## Examined files

SHA-256 hashes of the files behind these notes, so that others can check they
are looking at the same firmware. The files themselves are not published here.

| File | Size (bytes) | SHA-256 |
|---|---|---|
| `T-KTM2DEUC-1400.2.zip` (download) | 1375406746 | `0f30e46098495e88f809b637b977c7f3da55ae1603f3ce71d10bf057ace2ada4` |
| `T-KTM2DEUC/image/upgrade.msd` (inside the zip) | 1375189529 | `d913f5fc7e975dd0e7a3d05876886b57b803db08bad75872a780ce9bcfaae435` |

Files extracted from that image:

| File | SHA-256 |
|---|---|
| `/usr/bin/acr` | `161d74ce8e62df067b29eb38a53968d2c08762226bc1e1905756232565c2bbdf` |
| `/usr/bin/media-analytics-service` | `cd67114eb062409532dfc2690614438a43877c7387c3a582f364ba1d8a0d0e11` |
| `/usr/bin/samsung-analytics-relay-service` | `e211b52e5a6ea774878ba5c4f1f1e20226a08953285f41ba711a6fb40b4db60b` |
| `/usr/lib/systemd/system/acr.service` | `cf07e5242635bf6f56e41ba606bac537b413a2df12de0818a83944cad17c7c34` |
| `/usr/lib/systemd/system/acr.path` | `9da0b6f6930141fa34bcfb921f306c590062d08b67265f7e3f35d7311eaf6265` |
| `/usr/lib/systemd/system/media-analytics-service.service` | `076a824ac8ed4aa64809499c488c1eee76aba3c3f1564888dfda18dfbf9c71f7` |
| `/usr/lib/systemd/system/samsung-analytics-relay.service` | `9f772778594e3e28e15bb3b275f0a63118ea0eb5b8f7c94f8477e88585da7173` |

A matching hash shows that the file is the same. It does not confirm the
conclusions drawn from it. If the zip has been repackaged, compare
`upgrade.msd` instead.

## Separating evidence from inference

The notes try to keep three levels distinct:

1. **Observed in the image.** A file exists, a link has a particular target, a
   binary contains a particular string, or instructions implement a branch.
2. **Reasonable inference.** A target link suggests intended activation; a
   consent branch suggests an opt-out mechanism in that component.
3. **Not established.** Whether a service is running now, whether a host is
   contacted, what a request contains, or whether all collection paths share a
   control.

Where a claim depends on level 2 or 3, it is labelled as such. In particular,
an endpoint string is not a traffic observation, and a running process is not
an upload.

## Corrections

Two early simplifications were corrected during the work:

- **ACR startup.** The readiness-marker path was initially treated as the main
  startup gate. The image also links `acr.service` directly into the delayed
  boot target, so the marker is not established as the only trigger.
- **Consent decompilation.** An automatic decompiler dropped an argument and
  made the consent transitions look unreachable. The ARM disassembly showed
  the missing pointer and restored the branches.

Corrections are kept because the reasoning matters as much as the final claim.

## Device observations

Observations on the TV were limited to an owned device with developer access.
They were read-only where possible. This repository reports their results and
limits, not the full command transcripts or raw captures. Device addresses,
identifiers, signing material and network logs are omitted.

## What is not claimed

- No claim is made that every analytics path is covered by the viewing-consent
  setting.
- No claim is made that the listed endpoints receive data from this TV.
- No claim is made that withdrawing consent stops the processes themselves;
  the evidence concerns the collection path in one component.
- No finding here depends on a vulnerability or on changing system software.
