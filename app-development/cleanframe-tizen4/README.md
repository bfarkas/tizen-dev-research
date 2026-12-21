# CleanFrame for Tizen 4.0

This directory adapts [CleanFrame](https://github.com/nthnclrk/CleanFrame) 0.6.1
(commit `58ac92a`) for a 2018 Samsung TV running Tizen 4.0. The app is a normal
signed `.wgt`: it provides a full-screen app launcher interface, but it does
not replace Smart Hub or change the Home button.

The build script is for reproducing the package locally. No TV is contacted,
and built artifacts are ignored by git.

## Adaptations

The patch set in [`patches/`](patches/) changes only the generated checkout:

| Change | Reason |
|---|---|
| Lower `required_version` from 6.5 to 4.0 | Tizen 4.0 rejects the newer requirement |
| Open TV settings through `org.tizen.menu` with `MENUID=mainmenu` | The upstream settings ID belongs to a later TV generation |
| Remove the Art Mode tile | The art app is present on a non-Frame TV but does nothing visible |
| Reassert focus at 250, 900 and 1800 ms after resume | Tizen can restore the web view before remote-input focus settles |

Before reporting success, the script checks that the widget contains
`author-signature.xml` and `signature1.xml` and that the manifest has the
expected app ID and requires Tizen 4.0.

## Requirements

- Python 3.9 or newer
- Tizen Studio with the CLI and a configured signing profile
- Network access for the first upstream clone

## Build

Replace `your-profile-name` with your configured Tizen Studio signing profile name.

```sh
export TIZEN_PROFILE="your-profile-name"
./build.sh
```

A profile name is required; the script does not assume one. The default package
ID is `cleantv001`, producing the app ID `cleantv001.CleanFrame`. Override it
with a ten-character alphanumeric package ID:

```sh
TIZEN_PROFILE="your-profile-name" CLEANFRAME_PACKAGE_ID=myframe001 ./build.sh
```

Optional environment variables:

| Variable | Default |
|---|---|
| `TIZEN_SDK` | `$HOME/tizen-studio` |
| `TIZEN_PROFILE` | required |
| `CLEANFRAME_PACKAGE_ID` | `cleantv001` |
| `CLEANFRAME_APP_ID` | `<package>.CleanFrame` |
| `CLEANFRAME_COMMIT` | `58ac92a` |
| `CLEANFRAME_REPO` | upstream GitHub repository |

The signed widget is written to
`out/CleanFrame-tizen4-58ac92a.wgt`, with build metadata and its SHA-256 in
`out/build.json`. ZIP timestamps and signatures make repeated builds differ, so
record the hash of the artifact you actually install.

## Install

Connect to the TV's development interface and install the package. Replace
`<tv-ip>` with your TV's address.

```sh
sdb connect <tv-ip>:26101
tizen install -n out/CleanFrame-tizen4-58ac92a.wgt -s <tv-ip>:26101
```

Open the app from the TV's **Apps** screen. `tizen run` was not reliable for
`.wgt` apps on the tested firmware. Remove it from the Apps menu or with:

```sh
tizen uninstall -p cleantv001.CleanFrame -s <tv-ip>:26101
```

The app stores its preferences in its own `localStorage` space. It does not
modify system files, startup entries or the system launcher.

## Upstream

- Project: <https://github.com/nthnclrk/CleanFrame>
- Upstream license: see [`LICENSE.CleanFrame`](LICENSE.CleanFrame)
- Tizen 4.0 compatibility report:
  <https://github.com/nthnclrk/CleanFrame/issues/17>
- Compatibility notes:
  <https://github.com/nthnclrk/CleanFrame/blob/main/docs/compatibility.md>

See [the web-app guide](../fullscreen-web-apps.md) for the underlying manifest
and runtime details.
