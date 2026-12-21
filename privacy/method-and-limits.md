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
