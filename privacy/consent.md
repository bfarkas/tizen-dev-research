# Viewing-consent behavior in media analytics

The media-analytics binary contains a routine that reads the user's viewing
disclaimer or viewing-consent value and updates its internal collection state.
Static analysis of that routine and its callers showed a two-way transition:

- When the consent value changes to disabled, the component clears its
  viewing-agreed flag, unregisters the policy timer, calls its data-collection
  switch with `false`, removes a pending source and wakes a waiting thread.
- When the consent value changes to enabled, it sets the flag and starts the
  applicable network-time and policy-update path.
- The policy-data routine returns early while the viewing-agreed flag is false.

Taken together, this is evidence of an implemented opt-out path inside the
media-analytics component. Withdrawing viewing consent changes collection state
in the code rather than merely hiding a settings screen.

## Limits of the finding

This is stronger than finding a consent string in the binary, but it is still
a static finding. It does not show that:

- the TV's on-screen checkbox writes the value this routine reads in every
  case;
- every analytics, ACR or relay code path checks the same value;
- the services are stopped when consent is withdrawn, as opposed to remaining
  running with collection disabled;
- any particular network request did or did not happen on a live device.

The ACR and relay components were not shown to share this consent routine. A
separate opt-out path for those services should not be assumed from this
finding.

## Why decompiler output needed checking

An initial automatic decompilation dropped an output-pointer argument from the
consent call, which made the state-change branches look unreachable. Checking
the ARM instructions and restoring the function prototype brought the branches
back. The conclusion above follows the corrected disassembly, not the first
decompiler output.

This is a useful reminder for the rest of the analysis: a function name or type
recovered by a decompiler is an interpretation. Behavior should be tied to
instructions or observed runtime results when the conclusion depends on it.
