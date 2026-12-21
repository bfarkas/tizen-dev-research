# .NET UI apps on Tizen 4.0 TVs

A compiled C# Tizen.NET application can run as a normal signed `.tpk` on a
2018 Samsung TV running Tizen 4.0. This guide records the configuration that
worked on a UE55NU8009 with firmware `T-KTM2DEUC` 1400.2: a C# UI app using
ElmSharp and Tizen.NET, packaged with `tizen build-cs`, installed with
`tizen install` and launched with `tizen run` or from the TV's Apps screen.

This is app-level development. The app runs as an ordinary sandboxed
application and has no system privileges.

## What the TV provides

The firmware includes a .NET runtime and two launchers:

- `.NET Core 2.0` runtime files under `/usr/share/dotnet/`.
- Tizen.NET framework assemblies under `/usr/share/dotnet.tizen/framework/`.
- `dotnet-launcher` for UI applications with `type="dotnet"`.
- `dotnet-launcher-inhouse` for Samsung's service applications with
  `type="dotnet-inhouse"`.

On this firmware, the **UI application route** works: a `.tpk` with
`type="dotnet"`, target framework `netcoreapp2.0` and Tizen.NET 4.0.0 installs,
shows an ElmSharp window and responds to the remote.

The service route was not shown to work through the public developer channel. A
`type="dotnet-inhouse"` service app installed, but its `Main` did not run when
started from the development interface. Treat headless .NET services as
unverified.

The public Tizen Studio packages for this TV generation provide web and .NET
tooling, but no C/C++ native TV rootstrap or templates. A C# UI app is the
supported compiled-code route described here.

## Toolchain

The versions used for the tested build were:

| Piece | Version |
|---|---|
| Tizen Studio | 10.0 |
| Tizen CLI | 2.5.25 |
| Tizen.NET SDK | 1.0.3 |
| Tizen.NET API package | 4.0.0 |
| .NET Core SDK | 2.2.402 |
| Target framework | `netcoreapp2.0` |

Put the .NET 2.x SDK first on `PATH`. Newer .NET SDKs are not a drop-in
replacement for this target framework and Tizen SDK combination.

```sh
export PATH="$HOME/.dotnet:$HOME/tizen-studio/tools/ide/bin:$HOME/tizen-studio/tools:$PATH"
dotnet --version
tizen version
```

The first restore needs access to NuGet. Later builds can use the local cache.

A configured Tizen signing profile is required. The commands below use
`<profile>` as a placeholder. For a shared local setup that keeps these values
out of Git, see [local-configuration.md](local-configuration.md).

## Create a project

Tizen Studio's ElmSharp template is a starting point, but its defaults need
several changes for this TV:

1. Change the manifest profile from `common` to `tv`.
2. Use `type="dotnet"`, not `dotnet-inhouse`.
3. Use a short alphanumeric package ID and a matching application ID.
4. Target `netcoreapp2.0` and reference Tizen.NET 4.0.0 explicitly.

A minimal working project contains:

```text
MyApp/
├── MyApp.csproj
├── MyApp_App.cs
├── tizen-manifest.xml
├── tizen_dotnet_project.yaml   # optional
└── shared/res/MyApp.png
```

### MyApp.csproj

```xml
<Project Sdk="Tizen.NET.Sdk/1.0.3">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>netcoreapp2.0</TargetFramework>
    <AssemblyName>MyApp</AssemblyName>
    <RootNamespace>MyApp</RootNamespace>
  </PropertyGroup>
  <PropertyGroup Condition=" '$(Configuration)|$(Platform)' == 'Release|AnyCPU' ">
    <DebugType>None</DebugType>
  </PropertyGroup>
  <ItemGroup>
    <PackageReference Include="Tizen.NET" Version="4.0.0">
      <ExcludeAssets>Runtime</ExcludeAssets>
    </PackageReference>
  </ItemGroup>
</Project>
```

ElmSharp is included through the Tizen.NET package; a separate ElmSharp
reference is not needed.

### tizen-manifest.xml

```xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns="http://tizen.org/ns/packages"
          api-version="4"
          package="myapp00001"
          version="1.0.0">
  <profile name="tv" />
  <ui-application appid="myapp00001.MyApp"
                  exec="MyApp.dll"
                  type="dotnet"
                  multiple="false"
                  nodisplay="false"
                  taskmanage="true"
                  launch_mode="single">
    <label>My App</label>
    <icon>MyApp.png</icon>
    <metadata key="http://tizen.org/metadata/prefer_dotnet_aot" value="true" />
  </ui-application>
  <privileges>
    <privilege>http://tizen.org/privilege/internet</privilege>
  </privileges>
</manifest>
```

Manifest rules that matter:

- The profile is `tv`, not `common` and not the web-app profile `tv-samsung`.
- The application type is `dotnet`.
- `exec` is the assembly file name: `MyApp.dll`.
- The application ID is `<package>.<name>`, using the same ten-character
  package ID as the manifest.
- `api-version="4"` selects Tizen 4.0.
- Declare only the privileges the app uses. Plain LAN HTTP uses `internet`.

### MyApp_App.cs

A minimal ElmSharp UI app:

```csharp
using System;
using ElmSharp;
using Tizen.Applications;

namespace MyApp
{
    class App : CoreUIApplication
    {
        protected override void OnCreate()
        {
            base.OnCreate();

            var window = new Window("MyApp")
            {
                AvailableRotations = DisplayRotation.Degree_0
            };
            window.BackButtonPressed += (s, e) => Exit();
            window.Show();

            var box = new Box(window)
            {
                AlignmentX = -1,
                AlignmentY = -1,
                WeightX = 1,
                WeightY = 1
            };
            box.Show();

            var background = new Background(window) { Color = Color.White };
            background.SetContent(box);

            var conformant = new Conformant(window);
            conformant.Show();
            conformant.SetContent(background);

            var label = new Label(window)
            {
                Text = "Hello from Tizen .NET",
                Color = Color.Black
            };
            label.Show();
            box.PackEnd(label);
        }

        static void Main(string[] args)
        {
            Elementary.Initialize();
            Elementary.ThemeOverlay();
            var app = new App();
            app.Run(args);
        }
    }
}
```

Use the UI thread for ElmSharp objects. Move long-running work to a background
task and marshal UI updates back to the main loop.

The panel is 1920x1080 landscape, so the example keeps rotation fixed. Remote
arrow keys move focus between ElmSharp widgets; Enter activates the focused
widget and Back raises `BackButtonPressed`.

### Optional project metadata

`tizen build-cs` works without `tizen_dotnet_project.yaml`, but the IDE and
some CLI flows use it:

```yaml
csproj_file: MyApp.csproj
profile: tv
api_version: "4.0"
build_type: Debug
signing_profile: "<profile>"
files:
  - MyApp.csproj
  - MyApp_App.cs
  - tizen-manifest.xml
  - shared/res/MyApp.png
deps: []
```

The `-s <profile>` argument on the build command selects the signing profile.
Replace the placeholder in the YAML as well if you use the IDE.

Put the icon at `shared/res/MyApp.png`; a 117x117 PNG is sufficient. Other files
under `shared/res/` are packaged as resources and are readable by the app. Do
not store secrets in app resources.

## Build and sign

From the directory containing the project file:

```sh
tizen build-cs -s <profile> -- .
```

The output for the tested target framework is under:

```text
bin/Debug/netcoreapp2.0/myapp00001-1.0.0.tpk
```

Inspect the package before installing:

```sh
unzip -l bin/Debug/netcoreapp2.0/myapp00001-1.0.0.tpk
unzip -p bin/Debug/netcoreapp2.0/myapp00001-1.0.0.tpk tizen-manifest.xml
```

The archive should contain the manifest, the compiled assembly and its
dependency files, the icon and both signature files.

Builds are not bit-reproducible. Record the hash of the installed artifact:

```sh
shasum -a 256 bin/Debug/netcoreapp2.0/myapp00001-1.0.0.tpk
```

## Install, launch and remove

Connect to the TV on port 26101. The address varies by network.

```sh
sdb kill-server
sdb start-server
sdb connect <tv-ip>:26101
sdb devices

tizen install \
  -n bin/Debug/netcoreapp2.0/myapp00001-1.0.0.tpk \
  -s <tv-ip>:26101

tizen run -p myapp00001.MyApp -s <tv-ip>:26101
```

`tizen run` worked for this UI app but occasionally threw a `getPlatformInfo`
`NullPointerException`. Restarting SDB and reconnecting usually resolved it.
Opening the app from the TV's **Apps** screen is the reliable fallback.

Read-only checks:

```sh
sdb shell '0 applist'
sdb shell '0 runcheck myapp00001'
```

Remove it with:

```sh
tizen uninstall -p myapp00001 -s <tv-ip>:26101
```

App data may survive an uninstall. Use a new package ID when a clean data
directory is needed, or remove the app data explicitly if the platform allows
it.

## App capabilities and limits

The tested C# UI app could create an ElmSharp window, receive remote input, use
Tizen application lifecycle APIs, make LAN HTTP requests, and read and write
files in its own data directory. It could also call ordinary .NET libraries and
Tizen APIs allowed by its declared privileges.

The app remains inside the normal Tizen application sandbox:

- It cannot write protected system files.
- It cannot load arbitrary native libraries from its data directory.
- It has no general process or system-service access.
- It cannot read TV logs over the development connection.

Some system files are readable and the app data directory is writable, but
these are ordinary sandbox permissions, not system access.

## Diagnostics

Because log retrieval over the development connection is restricted, the app
can report progress to a development host over the LAN. Use a placeholder host
address in committed code:

```csharp
using System.Net.Http;
using System.Text;
using System.Threading.Tasks;

static readonly HttpClient Http = new HttpClient();

static void PostStatus(string text)
{
    Task.Run(async () =>
    {
        try
        {
            using (var body = new StringContent(text, Encoding.UTF8, "text/plain"))
            {
                await Http.PostAsync("http://<host-ip>:8000/status", body);
            }
        }
        catch
        {
            // Diagnostics must not bring down the app.
        }
    });
}
```

Run a listener on the development host. `python3 -m http.server` does not
accept POST requests, so use a small handler that prints each message:

```sh
python3 - <<'PY'
from http.server import BaseHTTPRequestHandler
from socketserver import TCPServer

class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        print(repr(body.decode("utf-8", "replace")), flush=True)
        self.send_response(204)
        self.end_headers()

TCPServer.allow_reuse_address = True
TCPServer(("", 8000), Handler).serve_forever()
PY
```

It accepts messages from any host on the LAN, so stop it when you are done.

Report useful state such as the app data path, API return values and concise
exception messages. Do not send credentials, full environment dumps or personal
data to a shared server.

## Troubleshooting

| Symptom | Likely cause |
|---|---|
| `dotnet` is a newer version | Put the 2.x SDK first on `PATH`; this target is `netcoreapp2.0`. |
| Restore fails | The first build needs network access to NuGet. |
| No `.tpk` under `netcoreapp2.0` | Check `TargetFramework` in the project file. |
| Install rejects the package | Check the manifest profile, API version, application ID and package ID. |
| App installs but no UI appears | Confirm the manifest uses `ui-application` with `type="dotnet"`, not `dotnet-inhouse`. |
| App exits immediately | An exception occurred before the UI loop. Add a concise early status report and try/catch. |
| `tizen run` reports a `getPlatformInfo` error | Restart SDB and retry, or launch from the Apps screen. |
| No network | Declare the `internet` privilege and check that TV and host are on the same LAN. |

## Not yet verified

- **Background/service .NET apps.** The service launcher did not run `Main`
  through the development interface. Use a UI app.
- **XAML, NUI and Xamarin.Forms templates.** These exist in Tizen Studio but
  were not validated on this TV. Start with ElmSharp.
- **Other Tizen versions.** Match the target framework and Tizen.NET package to
  the runtime installed on the particular TV.
