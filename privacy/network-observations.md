# DNS-blocking observation

A small experiment checked whether an owned TV's DNS queries exposed the
analytics domains identified in the firmware.

## Setup

The TV used the local network's DNS resolver, which kept a query log and
supported per-client block lists. A dedicated group was created for the TV.
The ACR and relay hostnames found in the firmware were placed on its deny list,
and the TV's existing DHCP client entry was moved into that group.

The relevant query log was checked after the change. At that point it contained
about 6,100 queries from the network. None matched the blocked ACR or Atlas
substrings.

## What this does and does not show

The result is consistent with the TV not querying those names during the
observation window. It is not evidence that the services are inactive or that
the TV sends no analytics data.

Limitations:

- The check was an absence of matching names in one DNS log, not packet
  capture. Encrypted DNS or direct connections to an IP address would not
  appear as the expected name.
- No post-change TV-originated query to the blocked names was observed, so the
  experiment did not demonstrate that blocking changed the TV's behavior.
- The query log could not show payloads, destinations reached by other host
  names, or data sent before the change.
- The services' runtime states were not established at the time.
- This was one small observation on one network and firmware version.

A stronger test would combine a longer baseline, timestamped service-state
observations and traffic capture on a controlled network. Until then, the
network observation should be read as a weak negative signal, not a conclusion
about collection.
