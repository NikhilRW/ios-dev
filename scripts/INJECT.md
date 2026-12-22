# SwiftUI hot reload on the Mac VM

Run from this checkout **on macOS**, using the simulator workflow you already have:

```sh
bash scripts/setup-inject.sh
```

Ruby and the `xcodeproj` gem are required. The script uses `bundle exec` when this
repository's bundle is installed, or a directly available `xcodeproj` gem otherwise.
If necessary, use your Ruby environment to run `bundle install` first.
It does not install gems, change Xcode selection, or configure the simulator.

The script:

- Installs the official GitHub release of InjectionIII into `/Applications` if
  missing (administrator approval may be requested). Existing installs are kept.
- Adds the Inject Swift package and links it to the native iOS app target.
- Enables simulator-only interposable linker flags in Debug and frontend command
  logging required by recent Xcode versions.
- Adds `import Inject`, `@ObserveInjection`, and `.enableInjection()` to
  `ContentView`, preserving the existing UI inside a `Group`.
- Adds a Debug/simulator-only bundle loader to `IOSApp` that watches this checkout.
- Backs up modified files under `.inject-backups/` before saving.
- Resolves Swift packages; it does **not** build or launch your app.

Then **build and run once in Debug** using your existing workflow. Save edits to
`ContentView.swift` on the Mac. Supported edits can update the running app without
another full build. Files edited locally on Windows must reach the Mac checkout.
Do not disable Xcode build logs: InjectionIII uses them to find compiler commands.

The standalone bundle workflow is supported on compatible Apple Silicon iOS
simulators. If injection does not watch/connect, open InjectionIII in your Mac
graphical session with this project (the setup script prints the exact command):

```sh
open /Applications/InjectionIII.app --args \
  -projectFile "$PWD/ios/rn_on_cloud_ios_simulator.xcodeproj" \
  -addDirectory "$PWD"
```

macOS may ask you to approve opening the downloaded application. The script does
not disable Gatekeeper, remove quarantine attributes, or change simulator security.
Custom paths are supported with `INJECTION_APP=/absolute/path/InjectionIII.app`.
Use `--skip-install` to require an existing installation, and `--skip-resolve` to
defer package resolution. Rerunning the script does not duplicate integration.
If you move the checkout or InjectionIII installation, rerun to update the loader.

Only the existing `ContentView` is instrumented. Additional SwiftUI views need:

```swift
import Inject

struct ExampleView: View {
    @ObserveInjection var inject

    var body: some View {
        Text("Edit me")
            .enableInjection()
    }
}
```

Changes to stored properties or type layout, new files, dependency changes, and
some other edits still require a normal rebuild. Injection is a development tool,
not permanent state storage or a way to ship native code updates.

References: [Inject](https://github.com/krzysztofzablocki/Inject),
[InjectionIII](https://github.com/johnno1962/InjectionIII).
