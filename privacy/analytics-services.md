# Analytics and ACR services in the firmware

The T-KTM2DEUC 1400.2 image contains three privacy-relevant services. The
observations below come from the service definitions, binaries and packaged
configuration. They describe what the firmware is capable of starting and what
endpoints its binaries reference, not what a particular TV has sent.
Hashes of the examined files are listed in
[method-and-limits.md](method-and-limits.md#examined-files).

| Service | Main executable | Runs as | Packaged activation evidence |
|---|---|---|---|
| ACR | `/usr/bin/acr` | `owner`, with the supplementary `recording` group | Delayed-boot target directly links both `acr.service` and `acr.path` |
| Media analytics | `/usr/bin/media-analytics-service` | `owner` | Enabled through a `multi-user.target.wants` link |
| Analytics relay | `/usr/bin/samsung-analytics-relay-service` | `system_fw` | D-Bus activation names the relay service; no target wants-link found in the examined catalog |

## ACR

ACR is the automatic-content-recognition service. Two activation paths are
present in the image:

- `acr.service` starts `/usr/bin/acr`. Its definition specifies restart on
  failure after a 90-second delay.
- `acr.path` watches for an ACR readiness marker and names `acr.service` as its
  unit.

Both the service link and the path link appear in the delayed-boot target. The
path condition is therefore not established as the only way the service can be
started. This corrects an earlier assumption that the readiness marker was the
sole startup gate.

The ACR binary references these endpoint strings:

- `acr0.samsungcloudsolution.com`
- `acr0.samsungcloudsolution.net`
- `acr-us-stg.internetat.tv`

A string in a binary shows that the address is built into the software. It does
not show that the address was contacted, how often, or what was sent.

## Media analytics

The media-analytics unit runs `/usr/bin/media-analytics-service` and restarts
when it exits. The unit file's install metadata names a starter target, but the
examined image contains an actual wants-link under `multi-user.target`. The
link is stronger evidence of intended boot activation than the metadata alone.

The binary references two OSB hosts:

- `osb.samsungqbe.com`
- `osbstg.samsungqbe.com`

The `stg` name appears to be a staging host. As with the ACR strings, its
presence does not establish that a production TV contacts it.

`osb.samsungqbe.com` was also seen in the TV's DNS queries during a
[separate observation](network-observations.md). That shows the name was looked
up, not that this service made the lookup or uploaded anything.

Media analytics also contains the viewing-consent logic described in
[consent.md](consent.md).

## Analytics relay

The analytics relay is a D-Bus-activated service. Its D-Bus service definition
names `samsung-analytics-relay.service`, whose executable is
`/usr/bin/samsung-analytics-relay-service` running as `system_fw`.

No wants-link for the relay was found in the examined file catalog. That is
consistent with activation on demand through D-Bus, but it does not prove the
relay never runs. Its binary references:

- `dc.di.atlas.samsung.com`
- a format string used to assemble other addresses

The firmware also contains configuration for a relay database, including an
upgrade path from an older database location. Schema and file names do not
reveal the database's contents, retention period or whether anything is ever
uploaded.

## What the evidence establishes

**Established by static inspection**

- These services and their executables are present in the firmware.
- The image contains service definitions, D-Bus activation metadata and target
  links that provide startup paths for them.
- The binaries contain Samsung endpoint strings.
- Media analytics contains code that responds to a viewing-consent value.

**Not established**

- Which of the services were running during any particular observation.
- Whether a TV contacts every referenced host, or only some of them.
- Whether any data was uploaded, what it contained or how long it was kept.
- Whether all collection paths respect the user-facing consent controls.

A running process would not by itself prove data collection either. That would
require connecting the process state to a specific code path and to observed
network traffic.
