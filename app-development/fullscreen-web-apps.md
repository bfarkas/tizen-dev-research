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
  `<package>.<name>`. A dotted package ID is rejected at install time with
  `install failed[118019]`.
- **`required_version` is a hard gate.** A package that requires Tizen 6.5 will
  not install on Tizen 4.0. Set the required version in your own manifest rather
  than editing an upstream project in place.
- **Use the `tv-samsung` profile.** This is the web-app profile; `tv` is used by
  the .NET app type.
- **Request only the privileges you use.** LAN HTTP needs the `internet`
  privilege. Launching other apps uses `application.launch`.
- **Enable `hwkey-event`** if the app needs to receive remote-control key
  events.
- **Network access** needs the `internet` privilege and an `<access>` entry,
  for example `<access origin="*" subdomains="true"/>` (narrow the origin if
  you can).
- Keep the package and application IDs stable across updates. Changing them
  creates a separate installed app and a separate data directory.

## Build and sign

```sh
tizen package -t wgt -s <profile> -o out -- path/to/app/
```

Tizen produces a signed widget with `author-signature.xml` and
`signature1.xml`. The file is named after the manifest's `<name>` (`My App.wgt`
for the example above), and some runs wrote it to
`<tizen-studio>/tools/ide/bin/out/` instead of the `-o` directory. Rename or
move it before installing; the commands below assume `out/MyApp.wgt`.

Signed builds are not bit-reproducible because ZIP metadata and the signature
envelope vary. Record the hash of the exact artifact that you install:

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
- `tizen run` was not reliable for `.wgt` apps on this firmware. Use
  `sdb shell '0 was_execute <package>.<name>'` or the Apps screen.
- SDB connections do not survive standby or a power cycle. Reconnect right
  before installing. If `sdb connect` fails although the TV's port is open, run
  `sdb kill-server`, `sdb start-server` and connect again.
- The development shell is deliberately restricted. Do not build an app or
  workflow that assumes general shell access, `dlog` retrieval, or file access
  over SDB. Use the web inspector below for console output.

Useful read-only checks from the development host:

```sh
sdb shell '0 applist'
sdb shell '0 runcheck myapp00001'
```

Uninstall a web app with its full application ID (the bare package ID was
refused as not existing):

```sh
tizen uninstall -p myapp00001.Home -s <tv-ip>:26101
```

## Debugging on the TV

Start the app in debug mode. The output ends with `port: <port>`:

```sh
sdb shell '0 debug myapp00001.Home'
sdb forward tcp:<port> tcp:<port>
curl http://127.0.0.1:<port>/json
```

The JSON lists a DevTools WebSocket for the page, which gives you the console
and JavaScript evaluation. The inspector is very old: network emulation and
request interception did not work. To simulate an outage, put a proxy you
control between the app and its server.

To drive the TV without its remote, send key codes over the TV's network remote
API (port 8002, after accepting the token prompt; port 8001 refused the
connection as unauthorized) or through Home Assistant's `remote.send_command`.
Home Assistant cannot hold a key down, so test long presses with the real
remote.

## Runtime constraints

The web engine is Chromium 56 (`Chrome/56.0.2924.0` in the TV browser's user
agent). The following rules avoid problems that showed up during development:

- **ES5 is the safe default.** A bundle built for `chrome56,es2017` also ran on
  the TV, so newer syntax works if your build targets that level. Do not use
  runtime APIs newer than ES2017.
- Avoid CSS that Chromium 56 lacks: `inset`, flex `gap`, grid,
  `backdrop-filter`, `:focus-visible` and `:focus-within`. Flexbox, `calc()`
  and custom properties work.
- Design for a fixed 1920x1080 stage and scale as a whole rather than building a
  responsive layout for arbitrary window sizes.
- Remote input arrives as keyboard events; see [Remote keys](#remote-keys).
- The app has no general filesystem or process access. It can use Tizen web
  APIs and network privileges that it declares.
- The physical Home button always opens Samsung Smart Hub. A third-party app
  cannot replace that behavior.
- In the TV's web browser, `localStorage` survived closing the browser and
  switching the TV off and on (not proven to be a cold boot).

## Remote keys

Map `keyCode` rather than `event.key`.

| Key | `keyCode` | Needs `tizen.tvinputdevice.registerKey` |
|---|---|---|
| Left, Up, Right, Down | 37, 38, 39, 40 | No |
| OK | 13 | No |
| Back | 10009 | No |
| Play/Pause | 10252 | Yes |
| Color keys | 403–406 | Yes (unregistered, only `keyup` arrived) |
| Number and media keys | Read with `getSupportedKeys()` | Yes |
| Back on the on-screen keyboard | 65385 | No |

A held OK key behaved differently in two apps: one saw a single `keydown` and
`keyup`, the other saw repeated `keydown` events. For long press, time from the
first `keydown`, ignore repeats, and use a timer or the `keyup`. The on-screen
keyboard's Back closes the keyboard but leaves the text field focused, so blur
it yourself.

## Network

A packaged app is not served from your server's origin, so the server must
allow cross-origin requests. Plain HTTP on the LAN worked. So did HTTPS and
secure WebSockets with a public Let's Encrypt certificate. An `<img>` cannot
send authorization headers, so protect private pictures another way, such as an
unguessable path that expires.

## Opening system screens

Tizen application APIs can ask the platform to open other installed apps.
These targets were verified on the tested firmware:

| Target | Call | Result |
|---|---|---|
| Samsung Home / Smart Hub | `tizen.application.launch('com.samsung.tv.csfs', ...)` | Opens Smart Hub |
| TV settings | App control with operation `http://tizen.org/appcontrol/operation/default`, target `org.tizen.menu`, data `MENUID=mainmenu` | Opens the main settings menu |
| Installed apps | `tizen.application.getAppsInfo(...)` | Returns installed public and user apps |

For other installed apps:

- The IDs in `0 applist` are not always the ones to launch. Netflix listed a
  store ID but launched through `tizen.application.launch` as
  `org.tizen.netflix-app`; launching the store ID that way left a black screen.
- `getAppsInfo` returned about 270 entries, including services and stubs, while
  Samsung's launcher showed about 44 apps. Filter on `show`, and on the
  ten-character store ID pattern plus the few Samsung apps you want.
- `getAppInfo(id).iconPath` loaded in an `<img>` for several apps. Not every
  app has one, so keep a fallback.
- Deep links through app control mostly did not work: one broadcaster's app
  opened the requested series, the others tried only opened the app.

Three details are easy to get wrong:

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

Do not treat page visibility as proof that the screen is on. An app restarted
by the TV in standby reported itself visible while the screen was dark.

## Running while hidden, and notification banners

With `background-support="disable"` the page is frozen while another app is in
front: timers and network stop. With `background-support="enable"` it kept
running under Netflix, stayed connected to its server and posted a banner from
there with the web `Notification` API.

- Add the `http://tizen.org/privilege/notification` privilege. The TV asks the
  user once, at the first `Notification.requestPermission()`.
- The TV draws the banner over the app in front. It has one OK button, and
  `onclick` reaches the hidden page. Pictures were not available.
- Stop your own slideshows and video when `document.hidden` is true.
- Not tested: whether the TV kills a hidden app when memory is short, or how
  this behaves after a reboot before the app has been opened.

## TV picture and picture-in-picture

`tizen.tvwindow` places the current TV source on the video plane, which sits
below the app's graphics. It needs the
`http://tizen.org/privilege/tv.window` privilege, and the page must be
transparent wherever the picture should show. The results below come from
UE55NU8009 tests on 2026-12-18, mostly with an HDMI source.

```js
// Whole screen, behind a transparent page:
tizen.tvwindow.show(success, failure, [0, 0, 1920, 1080], 'MAIN', 'BEHIND');

// A 624x351 tile in the top-right corner:
tizen.tvwindow.show(success, failure, [1248, 48, 624, 351], 'MAIN', 'FRONT');
```

An HDMI picture scaled into a tile this way was confirmed on screen. Check by
eye: a screen capture of the graphics plane does not include the video.

The limit is one live video path:

- `tizen.tvwindow.getAvailableWindows()` returned only `MAIN`, although the
  firmware's model configuration advertises a `tv.pip` feature.
- Showing the TV source while AVPlay was playing left the player `PAUSED`, with
  no error event (seen twice). An app stream plus HDMI did not work.
- With another app already playing video, `tvwindow.show` from a second app
  reported success but no HDMI picture appeared. In that state
  `tvwindow.setSource` never called back; the TV already reported that source.
  Do not treat the success callback as proof of a picture.

So a second video, whether a camera stream or HDMI, was not possible. What did
work is the reverse of a video tile: show the TV source full screen with
`'BEHIND'` and draw a small still image over it in the page, such as a camera
snapshot reloaded every few seconds. It is a picture, not video. Close it on
Back and when the app is hidden.

This does not put a tile over another app. A newly launched app takes the whole
screen and the app below it becomes hidden (YouTube went black). We found no
app-level API for a small window that stays on top without taking focus.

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
- count on running forever while hidden (see
  [background support](#running-while-hidden-and-notification-banners));
- write system files or load arbitrary native libraries from its data;
- read TV logs or files through the development connection.

Media capabilities and the launcher belong to the platform. See
[media-and-custom-home.md](media-and-custom-home.md) for what that means in
practice.
