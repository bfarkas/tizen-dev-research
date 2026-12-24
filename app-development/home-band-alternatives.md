# Home-band replacement: what tiz0wn shows

An assessment of
[sebastianspicker/tiz0wn](https://github.com/sebastianspicker/tiz0wn) against
our UE55NU8009 (Tizen 4.0) work. This note records the architectural
conclusions and design lessons only. It deliberately does not reproduce the
project's exploit chain, trigger details, system database edits, offsets or
payloads. [vetro-assessment.md](vetro-assessment.md) does the same for a
launcher/debloater project.

## Verdict

- **No app-level route to the Home button.** The project confirms what our
  notes already state: Samsung's Home band and launcher are platform
  behaviour. A signed third-party app cannot claim the Home key or replace
  Smart Hub.
- **Their Home-band replacement is a system modification, not an app feature.**
  It needs root, and the mechanism is specific to their reference set: a 2020
  Q60T on Tizen 5.5 (`T-NKLDEUC`). Tizen 6.x uses a different mechanism again.
  Nothing in the project shows the same method on Tizen 4.0 or on
  `T-KTM2DEUC`.
- **Even with root, it is half-done.** On their reference TV, Home opens their
  band over the live picture, but a second Home press does not close it, Back
  lands in Samsung's band, remote keys can go to the wrong window, and every
  trial was restored. There is no permanent applied state to copy.
- **Useful parts are design knowledge, not a takeover method.** The band UI
  and window-layering lessons below are the transferable part.

## What the project does, at a high level

- A signed full-screen web app draws a typographic menu band. Over live TV or
  HDMI it uses a transparent page with `tvwindow` behind it, the same approach
  documented in [fullscreen-web-apps.md](fullscreen-web-apps.md).
- To make the physical Home key open that app instead of Samsung Smart Hub
  (`com.samsung.tv.csfs`), the platform's key-routing rule database must be
  edited so the key service launches the app as a managed partial-window app.
  That database is system-owned and requires root.
- The edit is reloaded live by a system service on Tizen 5.5; Tizen 6.5 uses a
  different default-app setting. The project explicitly found the newer method
  did not exist on Tizen 5.5, so the routing mechanism cannot be assumed to
  exist on Tizen 4.0 either.
- Their app lists installed apps and inputs, launches them, and keeps the
  picture behind the band only for TV/HDMI. Like our findings, they found no
  app-level overlay above another running app.

## Transferable lessons

- **Band legibility over arbitrary video.** A photo or blurred backdrop cannot
  be trusted when a white or busy picture is playing. Use a fixed lower-third
  gradient scrim and verify WCAG contrast (at least 4.5:1) against white,
  mid-grey and busy frames. The project tests this automatically.
- **Plan for no live source.** "Band over the picture" only works while the
  main source is live TV or HDMI. Over a store app there is no app-level
  overlay; show an opaque full home instead of a transparent page over black.
- **Keep motion over the video plane simple.** The project saw flicker from
  per-item opacity transitions over the video plane on Chromium 69. Our web
  engine is Chromium 56, which is older; avoid transitions on video overlays
  and only add motion that is tested on the TV.
- **Keep escapes and recovery explicit.** Stay one step away from Samsung Home
  and Settings. Any future system-level remap would need a saved baseline, a
  tested restore, a remote-only escape and a boot guard before being applied;
  the project treats those as prerequisites, not extras.
- **Keep UI and privileged helpers separate if both exist.** Their design
  notes split the menu from the service that needs privilege so a UI crash
  does not remove recovery. Our signed web app has no privileged service, so
  this is only a principle to keep in mind.

## What is not transferable

- **No root route for our TV.** The project's root routes target other models
  and firmware generations; its coverage matrix has no Tizen 4.0 or
  `T-KTM2DEUC` entry. It explicitly warns that offsets, paths and routing are
  per-build and that sibling models are not interchangeable.
- **No Home-key remap for us.** The mechanism belongs to the platform and
  firmware generation. Its prerequisites and risks are outside this
  repository's scope: [media-and-custom-home.md](media-and-custom-home.md)
  already classifies launcher replacement as a firmware change, and
  [CONTRIBUTING.md](../CONTRIBUTING.md) excludes exploit techniques and
  privilege-escalation material.
- **No solved close/Back behaviour.** Their open issues show the hard part is
  not drawing the menu; it is the platform's window, key-focus and
  back-stack rules. None of that is available to a signed app.

## Practical position

Keep the signed full-screen app with power-on launch as the app-level custom
home. If we build a band-style interface, use the legibility, fallback and
motion notes above. Treat physical Home-button takeover on this TV as a
separate, unverified platform-modification research question outside the
scope of this repository.
