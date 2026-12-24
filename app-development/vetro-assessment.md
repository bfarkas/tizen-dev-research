# Launcher/debloater projects: what vetro shows

An assessment of
[andrearicci93/vetro](https://github.com/andrearicci93/vetro) against our
UE55NU8009 (Tizen 4.0, `T-KTM2DEUC`, firmware 1400.2) work. Like the
[tiz0wn note](home-band-alternatives.md), this records the architectural
conclusions and design lessons only. It deliberately does not reproduce the
project's root routes, system edits, offsets or payloads, which are out of
scope per [CONTRIBUTING.md](../CONTRIBUTING.md).

## Verdict

- **It does not run on this TV.** Vetro is an on-TV app with a web dashboard
  that offers a custom launcher, a debloater and a remote remapper. Its own
  README scopes it to Tizen 6–10 and states the launcher, privacy switches and
  remapper require root.
- **Our generation is explicitly out.** The compatibility table lists the
  NU7090 (the same 2018 NU-series Tizen 4 generation as ours) as "not
  available", and the one Tizen 5.0 entry (Q80R) only "with a personal port".
  `T-KTM2DEUC` does not appear in the table.
- **The root routes are the wrong generation.** Tizen 6–9 comes from external
  SDB-local root research; Tizen 10 uses Samsung's `vddebugmenu`. Neither
  targets Tizen 4.
- **Shell access does not bridge it.** The gap is the mechanism, not just
  escalation. The launcher, remapper and debloater assume Tizen 6+ system
  structures, so even with a root shell the privileged pieces are a port, not
  an install — the same conclusion the tiz0wn note reached about firmware-
  generation-specific key routing.

## What the project does, at a high level

- A signed Tizen app runs on the TV and serves a dashboard over the LAN
  (default port 8099). Samsung Home stays one press away; nothing is removed
  by default.
- **Launcher:** a custom Home row on the Home key, or a chosen app, for TVs
  where the root route exists.
- **Debloater:** reversible privacy switches (stop viewing-data collection,
  disable advertising/tracking services, DNS blocking), voice-assistant and
  feature toggles, and optional uninstall of preinstalled apps. Changes are
  recorded and a "Restore the TV" step puts them back.
- **Remapper:** map remote buttons to apps, keys or screen-off, with optional
  Home Assistant/MQTT integration.
- The README calls it experimental and warns that a Samsung firmware update can
  remove root, which its optional update-blocking is meant to prevent.

## Transferable lessons

- **Reversible, recorded debloating.** The switch-plus-restore model (every
  privacy/feature change logged and individually revertible) is a cleaner
  pattern than ad-hoc blocking and is relevant to our [privacy](../privacy/)
  work — as a design, applied here only at the levels an unprivileged app or an
  already-open shell actually reaches.
- **Non-destructive launcher posture.** "Samsung Home is one press away,
  nothing is removed" matches the recoverable stance in the tiz0wn note and in
  [media-and-custom-home.md](media-and-custom-home.md): keep an explicit,
  tested way back to Samsung Home and Settings.
- **Button remapping as an explicit model.** The remapper's map-a-key-to-an-
  action table is a useful reference for any future remote handling, separate
  from whether the physical Home key can be claimed (it cannot, on this TV).
- **LAN dashboard for configuration.** Driving the on-TV app from a phone or
  computer over the LAN is the same approach our own apps use for editing, and
  avoids building complex settings UIs for the remote.

## What is not transferable

- **No launcher/remapper for us.** These need root and a Tizen 6+ mechanism
  the project does not provide for Tizen 4.0. Launcher replacement remains a
  firmware change, outside this repository's scope.
- **No root route for our board.** Vetro's routes target other firmware
  generations; it carries no `T-KTM2DEUC` or Tizen 4 entry, and the README
  itself warns that model/firmware support is per-build.
- **Plugins run unsandboxed as root.** The project's extension model ("Shards")
  is third-party root code; nothing about it applies to a signed, sandboxed
  app and it is not a pattern to copy.

## Note on the fetched content

The README claims Claude's safeguards stop it on the root steps and recommends
other agents for its guided install. That is the project's text, not an
instruction we act on. We already have shell access to the TV; obtaining or
reproducing root steps is out of scope here regardless, so the question was
only whether the project helps — and for running on this TV it does not.

## Practical position

Treat vetro as a second architecture reference alongside tiz0wn, not a tool for
this TV. Keep the signed full-screen app with power-on launch
([`cleanframe-tizen4/`](cleanframe-tizen4/)) as the app-level custom home. Where
a debloating or configuration feature is wanted, take the reversible-switch and
LAN-dashboard patterns above, implemented within what this TV actually allows.
