# DNS query observation

A local DNS resolver's query log was used to check whether an owned TV looked up
the analytics hostnames identified in its firmware. Two reads of the log on
31 October 2026 give a clearer picture than a simple "no matches", but they
also show why the result is still limited.

## Setup

The TV used the local resolver for DNS, and the resolver kept a per-client
query log. A TV-specific blocking group was created. It contained exact deny
entries for:

- `acr0.samsungcloudsolution.com`
- `acr0.samsungcloudsolution.net`
- `dc.di.atlas.samsung.com`

The resolver's blocking feature was enabled before the query window described
below. At first, however, only the TV's wired-network client entry was assigned
to the TV group. The TV was using Wi-Fi. Its wireless client therefore remained
in the resolver's Default group and received that group's broader block lists
instead of the three targeted rules.

The wireless client was moved into the TV group later, after the query-log
check. No fresh TV query observation was made after that correction because the
TV was then powered off. The counts below therefore describe the earlier
configuration, not the final one.

## What the query log showed

At an earlier inspection, the resolver's client filter for the TV showed
**6,113 queries**. That view did not record the start and end of the period it
covered, or how many of those queries came before or after the blocking change.
The count is therefore useful only as an indication of logged activity on that
client, not as a denominator for the later observation.

A second pass read the **1,000 most recent query rows** for the TV. This was the
resolver interface's row limit, not the TV's total number of queries.

- All 1,000 rows fell between **00:54 and 01:35 local time on 31 October
  2026**, a span of about 41 minutes. How much of that time the TV was actually
  on and using the network was not recorded.
- All 1,000 rows came after blocking had been enabled, but while the wireless
  client was still in the Default group described above. The exact time the
  blocking change was saved was not recorded, but a configuration record last
  saved at 00:40, 14 minutes before the first row, already lists blocking as
  enabled.
- Of those rows, **821 were denied and 179 were allowed**.
- None of the 1,000 rows matched the three ACR and Atlas hostnames.
- Whether the two apparent staging hosts found in the firmware,
  `acr-us-stg.internetat.tv` and `osbstg.samsungqbe.com`, appeared was not
  recorded.
- `osb.samsungqbe.com` did appear, and was allowed. This is one of the two hosts
  [referenced by the media-analytics binary](analytics-services.md#media-analytics).
  It was not on the targeted deny list. How many times it was queried was not
  recorded here.
- Other Samsung hostnames appeared too, including several content-delivery
  hosts that were denied by the broad block list. Names from other services
  were also present. The TV's lookups were therefore reaching this resolver.

The absence of ACR and Atlas names is therefore not an artifact of the TV
making no DNS queries at all during the window. It does mean that those
particular names were not looked up through this resolver in those 1,000 rows.

## What this does and does not show

The observation supports a modest statement: during a 41-minute window in
which the TV made at least 1,000 DNS queries through the local resolver, it did
not query the three ACR and Atlas hostnames by name. It did query
`osb.samsungqbe.com`, a hostname referenced by the media-analytics binary.

The `osb.samsungqbe.com` lookup shows that something on the TV resolved that
name. It does not show which process asked for it, whether a connection
followed, or whether any data was sent.

The absence of the ACR and Atlas names does not show that the TV never contacts
those services or sends no analytics data:

- Only the latest 1,000 rows were read, not the full log. The earlier 6,113
  count had no recorded time window and cannot fill that gap.
- The TV was not yet in the group containing the targeted three rules, so this
  is not a measurement of those rules blocking queries. It is an observation of
  which names were queried.
- Most of the rows were denied queries. Retries after a denial may have inflated
  the row count, and blocked hosts may have kept the TV from reaching the point
  where it would look up other names. An unblocked TV might behave differently.
- A missing name does not exclude cached answers, direct connections to an IP
  address, another DNS path such as DNS-over-HTTPS, or traffic outside the
  observation window.
- The log records names and resolver decisions, not payloads or whether any
  service was running.
- The wire was not captured, and no post-correction check was made after the
  TV was assigned to the targeted group.
- This was one observation on one network and firmware version.

A stronger test would record a longer baseline with actual TV power state,
apply the final group configuration, and capture traffic on a controlled
network. Until then, the result should be read as narrow evidence of what the
resolver saw, not as proof of what the TV does in general.
