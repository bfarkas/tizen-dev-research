# Full-screen web apps on Tizen 4.0 TVs

Practical notes from building, signing, installing and running a signed `.wgt`
on a 2018 Samsung UE55NU8009 with Tizen 4.0. Everything described here is an
ordinary sandboxed application using public developer tooling.

## Toolchain

| Piece | Tested with |
|---|---|
| Tizen Studio | 10.0 |
| Tizen CLI | 2.5.25 |
| SDB | Tizen Studio's bundled version |
| Node.js | 22+ (only needed by the CleanFrame build) |

Tizen Studio does not necessarily put its CLI on `PATH`. For a default macOS
installation:

```sh
export PATH="$HOME/tizen-studio/tools/ide/bin:$HOME/tizen-studio/tools:$PATH"
```

A configured signing profile is required. Create an author certificate in
Tizen Studio's Certificate Manager and note the profile name; the commands below
refer to it as `<profile>`. To share the SDK path, profile name and TV address
across checkouts, see
[local-configuration.md](local-configuration.md).

## Project structure and manifest

A web app is a directory containing `config.xml`, `index.html`, assets and an
icon. A working Tizen 4.0 manifest looks like this:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<widget xmlns="http://www.w3.org/ns/widgets"
        xmlns:tizen="http://tizen.org/ns/widgets"
        id="https://example.invalid/app" version="1.0.0" viewmodes="maximized">
  <tizen:application id="myapp00001.Home" package="myapp00001" required_version="4.0"/>
  <content src="index.html"/>
  <name>My App</name>
  <icon src="icon.png"/>
  <feature name="http://tizen.org/feature/screen.size.normal.1080.1920"/>
  <tizen:profile name="tv-samsung"/>
  <tizen:privilege name="http://tizen.org/privilege/application.launch"/>
  <tizen:privilege name="http://tizen.org/privilege/application.info"/>
  <tizen:privilege name="http://tizen.org/privilege/tv.inputdevice"/>
  <tizen:setting screen-orientation="landscape" context-menu="disable"
                 background-support="disable" encryption="disable"
                 install-location="auto" hwkey-event="enable"/>
</widget>
```

Rules that matter on this TV generation:

- **Package IDs are short and alphanumeric.** The `package` value must be
  exactly ten alphanumeric characters with no dots; the application ID is
  `<package>.<name>`. A dotted package ID is rejected at install time.
- **`required_version` is a hard gate.** A package that requires Tizen 6.5 will
  not install on Tizen 4.0. Set the required version in your own manifest rather
  than editing an upstream project in place.
- **Use the `tv-samsung` profile.** This is the web-app profile; `tv` is used by
  the .NET app type.
- **Request only the privileges you use.** LAN HTTP needs the `internet`
  privilege. Launching other apps uses `application.launch`.
- **Enable `hwkey-event`** if the app needs to receive remote-control key
  events.
- Keep the package and application IDs stable across updates. Changing them
  creates a separate installed app and a separate data directory.

## Build and sign

```sh
tizen package -t wgt -s <profile> -o out -- path/to/app/
```

Tizen produces a signed widget with `author-signature.xml` and
`signature1.xml`. Signed builds are not bit-reproducible because ZIP metadata
and the signature envelope vary. Record the hash of the exact artifact that you
install:

```sh
shasum -a 256 out/MyApp.wgt
```

For a reproducible project layout, see
[`cleanframe-tizen4/`](cleanframe-tizen4/), whose script checks out a pinned
upstream revision, applies a small patch set to the generated build, packages
it and validates the signed manifest.

## Install and launch

Enable Developer Mode on the TV, allow the development host, and connect SDB to
the TV's LAN address on port 26101. The address changes with the network.

```sh
sdb connect <tv-ip>:26101
tizen install -n out/MyApp.wgt -s <tv-ip>:26101
```

The app then appears at the end of the TV's **Apps** screen and can be opened
with the remote.

Observed behavior on the tested set:

- `tizen install` works with a normal author and distributor signature. A
  separate install-permit step was not required.
- Reinstalling over a running app replaces the installed version; reopen the
  app afterwards.
- `tizen run` was not reliable for `.wgt` apps on this firmware. Launching from
  the Apps screen was the dependable path.
- SDB connections do not survive standby or a power cycle. Reconnect before
  installing again.
- The development shell is deliberately restricted. Do not build an app or
  workflow that assumes general shell access, log retrieval, or file access over
  SDB.

Useful read-only checks from the development host:

```sh
sdb shell '0 applist'
sdb shell '0 runcheck myapp00001'
```

Uninstall with:

```sh
tizen uninstall -p myapp00001 -s <tv-ip>:26101
```

## Runtime constraints

The web runtime on this generation is old. The following rules avoid problems
that showed up during development:

- Write **ES5-compatible JavaScript**. Avoid syntax introduced after ES5 in the
  app's main runtime path.
- Avoid modern CSS layout features such as `inset` and flex `gap`. Use explicit
  positions, margins and transforms where necessary.
- Design for a fixed 1920x1080 stage and scale as a whole rather than building a
  responsive layout for arbitrary window sizes.
- Remote input arrives as keyboard events. Map `keyCode` rather than
  `event.key`; arrow keys, Enter/OK and Back work without registering every key.
- The app has no general filesystem or process access. It can use Tizen web
  APIs and network privileges that it declares.
- The physical Home button always opens Samsung Smart Hub. A third-party app
  cannot replace that behavior.

## Opening system screens

Tizen application APIs can ask the platform to open other installed apps.
These targets were verified on the tested firmware:

| Target | Call | Result |
|---|---|---|
| Samsung Home / Smart Hub | `tizen.application.launch('com.samsung.tv.csfs', ...)` | Opens Smart Hub |
| TV settings | App control with operation `http://tizen.org/appcontrol/operation/default`, target `org.tizen.menu`, data `MENUID=mainmenu` | Opens the main settings menu |
| Installed apps | `tizen.application.getAppsInfo(...)` | Returns installed public and user apps |

Two details are easy to get wrong:

- Launching `org.tizen.menu` without the app-control arguments left the caller
  stuck on this firmware. Use the `MENUID` form.
- The menu identifiers and the set of preinstalled apps are firmware-specific.
  Check the device instead of assuming they are universal.
- Some apps, such as the art-mode app on Frame models, can be present on a
  non-Frame TV while doing nothing visible. Verify hardware support separately
  from app presence.

## Focus after returning from another app

When a native app takes the foreground, a web app is paused. On return, Tizen
can resume the web view before input focus has settled: the UI looks correct
but the remote does not respond until the user presses Back extra times.

Reassert focus shortly after the resume event instead of only once:

```js
function refocusSoon() {
  [250, 900, 1800].forEach(function (ms) { setTimeout(focusStage, ms); });
}

window.addEventListener('focus', function () {
  focusStage();
  refocusSoon();
});

document.addEventListener('visibilitychange', function () {
  if (!document.hidden) {
    focusStage();
    refocusSoon();
  }
});
```

Also clear any held-key state on `blur` and when the document becomes hidden.
Otherwise a key held across the transition can remain logically pressed.

## Test checklist

Test on the TV, not only in a desktop browser preview:

1. The app installs, appears in Apps and opens with the remote.
2. At 1920x1080 nothing is clipped and focus states are easy to see.
3. Arrow keys reach every control; Enter activates; Back behaves consistently.
4. Launching another app and returning leaves the app responsive.
5. Settings survive closing and reopening the app.
6. The Home button still reaches Samsung Smart Hub.
7. Standby and wake, and a full power cycle, leave the app launchable.
8. After visiting TV settings, remote input works within about a second without
   extra Back presses.
9. Long-running screens do not accumulate timers or unbounded state.

Record the firmware version and the SHA-256 of the installed package with the
result.

## Limits of an app

A signed app can provide a full-screen interface, launch allowed apps, use the
platform media player and store its own preferences. It cannot:

- replace Smart Hub or take over the Home button;
- run persistently in the background while hidden;
- write system files or load arbitrary native libraries from its data;
- read TV logs or files through the development connection.

Media capabilities and the launcher belong to the platform. See
[media-and-custom-home.md](media-and-custom-home.md) for what that means in
practice.
