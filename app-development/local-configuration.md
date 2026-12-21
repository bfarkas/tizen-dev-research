# Local development configuration

The public examples use placeholders such as `<profile>`, `<tv-ip>` and
`<host-ip>`. Real values belong to your development environment, not to this
repository. This page describes one shared place for them so every app checkout
can use the same settings.

## What is shared

| Setting | Where it lives |
|---|---|
| TV address and SDB port | Local user configuration |
| Development host address | Local user configuration |
| Tizen SDK location | Local user configuration, defaulting to `$HOME/tizen-studio` |
| Signing profile **name** | Local user configuration |
| Author certificate, distributor certificate and private key | Tizen Studio's global profile store |
| App package and application IDs | The app's own manifest |

Signing material is already global across projects: Tizen Studio stores the
certificate profile once under the user's profile directory, and any project
can select it by name. There is no reason to copy a `.p12` file, certificate or
password into another repository. The shared configuration stores only the
profile name and the SDK path.

Device identifiers such as a TV's DUID are also managed by Tizen tooling. If an
app needs a value while developing, supply it through the local environment or
an untracked generated file rather than committing it to an app resource.

## Create the local configuration

Create `~/.config/tizen-dev/config.sh` with permissions that only your user can
read:

```sh
mkdir -p ~/.config/tizen-dev
chmod 700 ~/.config/tizen-dev
$EDITOR ~/.config/tizen-dev/config.sh
chmod 600 ~/.config/tizen-dev/config.sh
```

Example contents:

```sh
# Tizen SDK and the signing profile configured in Tizen Studio.
TIZEN_SDK="$HOME/tizen-studio"
TIZEN_PROFILE="your-profile-name"

# Current TV address on the development LAN.
TV_HOST="192.0.2.10"
TV_SDB_PORT="26101"

# This development machine's address, when an app needs to reach a local server.
DEV_HOST="192.0.2.20"
```

Use plain assignments as shown. With the `VAR="${VAR:-value}"` form, a value
already exported in the shell wins, so sourcing the loader again after editing
this file would keep the old address.

The addresses shown above are documentation placeholders, not suggested
values. Replace them with the current local addresses. The TV address can
change when DHCP assigns a new lease; keep it in this one file rather than in
individual projects. Tizen Studio also keeps its own copy of the signing
profile under its user-data directory, so do not duplicate the certificates.

Do not store certificate passwords or private keys in this file. Put them in
Tizen Studio's certificate manager; its profile mechanism passes them to the
signing tools without project files containing them.

## Use it from any checkout

The public repository includes a small loader. Source it before working in any
Tizen project:

```sh
source /path/to/tizen-dev-research/scripts/tizen-dev-env.sh
```

It reads `~/.config/tizen-dev/config.sh`, sets `TV_SDB_TARGET` to
`$TV_HOST:$TV_SDB_PORT`, and exports the variables. Source it again after
changing the file. To use a different file,
set `TIZEN_DEV_CONFIG` before sourcing.

Typical use from any app repository:

```sh
source /path/to/tizen-dev-research/scripts/tizen-dev-env.sh

export PATH="$TIZEN_SDK/tools/ide/bin:$TIZEN_SDK/tools:$PATH"

# Web app
tizen package -t wgt -s "$TIZEN_PROFILE" -o out -- app/
sdb connect "$TV_SDB_TARGET"
tizen install -n out/MyApp.wgt -s "$TV_SDB_TARGET"

# .NET UI app
tizen build-cs -s "$TIZEN_PROFILE" -- .
tizen install -n bin/Debug/netcoreapp2.0/myapp00001-1.0.0.tpk -s "$TV_SDB_TARGET"
```

Project build scripts can read the same exported variables. For example, the
CleanFrame build only needs:

```sh
source /path/to/tizen-dev-research/scripts/tizen-dev-env.sh
TIZEN_PROFILE="$TIZEN_PROFILE" ./build.sh
```

The private research checkout can source the same loader and use the same
values. There is no need to copy settings between repositories or link one
repository into another.

## Keeping values out of published files

- Values in `~/.config/tizen-dev/config.sh` are never committed. The public
  repository ignores common local configuration names as a backstop, but the
  file is intentionally outside the working tree.
- App code should use a placeholder or a value injected during the build. Do
  not edit a documented example to contain the real address and then commit it.
- For diagnostics, a development-only value can be written to an ignored file
  under `out/`, `bin/` or `.work/`. Keep the committed app source independent of
  your LAN.
- Public documentation keeps placeholders. A private checkout may use the same
  loader, but it must not be copied into the public repository.
- To move the settings to another machine, transfer the local file through a
  secure channel or secret manager and recreate the Tizen signing profile on
  that machine. Do not put the configuration or certificates in Git history.
