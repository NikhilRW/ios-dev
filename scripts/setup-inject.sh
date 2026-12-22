#!/bin/bash
# Run on the Mac that hosts this checkout and its existing iOS simulator.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT="$ROOT/ios/rn_on_cloud_ios_simulator.xcodeproj"
TARGET="rn_on_cloud_ios_simulator"
APP="${INJECTION_APP:-/Applications/InjectionIII.app}"

usage() {
    cat <<'HELP'
Usage: bash scripts/setup-inject.sh [--skip-install] [--skip-resolve]

Sets up Inject for this repository's native SwiftUI app.
Installs InjectionIII if missing, backs up changed project/source files, adds
Inject and Debug simulator settings, and resolves Swift packages.
Does not create, boot, erase, or configure a simulator.

Options:
  --skip-install   Require an existing InjectionIII installation.
  --skip-resolve   Leave Swift package resolution to your next Xcode build.

Environment:
  INJECTION_APP    Existing/custom install path (default /Applications/InjectionIII.app).
                  The simulator must be able to read this path.
  DEVELOPER_DIR    Optional Xcode developer directory, respected by xcrun/xcodebuild.

Requirements: macOS, full Xcode, Ruby with the xcodeproj gem.
If the repository bundle is installed it is used; otherwise a directly available
xcodeproj gem is used. Missing gems are not installed automatically.
HELP
}

INSTALL=1
RESOLVE=1
for arg in "$@"; do
    case "$arg" in
        --skip-install) INSTALL=0 ;;
        --skip-resolve) RESOLVE=0 ;;
        --help|-h) usage; exit 0 ;;
        *) echo "Unknown argument: $arg" >&2; usage >&2; exit 1 ;;
    esac
done

[[ "$(uname -s)" == Darwin ]] || {
    echo "Run this script on your Mac VM, not Windows/Linux." >&2
    exit 1
}
[[ "$APP" == /* ]] || { echo "INJECTION_APP must be an absolute path." >&2; exit 1; }
[[ -d "$PROJECT" ]] || { echo "Missing project: $PROJECT" >&2; exit 1; }
for tool in ruby xcrun xcodebuild curl ditto shasum; do
    command -v "$tool" >/dev/null || { echo "Missing tool: $tool" >&2; exit 1; }
done
xcodebuild -version
xcrun --find swiftc >/dev/null

cd "$ROOT"
RUBY=(ruby)
if command -v bundle >/dev/null && bundle exec ruby -rlogger -rxcodeproj -e '' 2>/dev/null; then
    RUBY=(bundle exec ruby)
elif ! ruby -rlogger -rxcodeproj -e '' 2>/dev/null; then
    echo "Missing Ruby xcodeproj gem. Run 'bundle install' here, or install" >&2
    echo "xcodeproj into your active Ruby environment, then rerun this script." >&2
    exit 1
fi

WORK="$(mktemp -d "${TMPDIR:-/tmp}/setup-inject.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

if [[ ! -d "$APP" ]]; then
    [[ "$INSTALL" == 1 ]] || { echo "InjectionIII not found: $APP" >&2; exit 1; }
    echo "Downloading InjectionIII from its official GitHub release..."
    curl --fail --show-error --silent --location --retry 3 \
        https://api.github.com/repos/johnno1962/InjectionIII/releases/latest \
        -o "$WORK/release.json"
    ruby -rjson -e '
        release = JSON.parse(File.read(ARGV[0]))
        asset = release.fetch("assets").find { |a| a["name"] == "InjectionIII.app.zip" }
        abort "Release has no InjectionIII.app.zip asset" unless asset
        url = asset.fetch("browser_download_url")
        abort "Unexpected download URL" unless url.start_with?(
          "https://github.com/johnno1962/InjectionIII/releases/download/"
        )
        File.write(ARGV[1], url)
        File.write(ARGV[2], asset["digest"].to_s)
    ' "$WORK/release.json" "$WORK/url" "$WORK/digest"
    curl --fail --show-error --location --retry 3 \
        "$(cat "$WORK/url")" -o "$WORK/InjectionIII.zip"
    DIGEST="$(cat "$WORK/digest")"
    if [[ "$DIGEST" == sha256:* ]]; then
        printf '%s  %s\n' "${DIGEST#sha256:}" "$WORK/InjectionIII.zip" \
            | shasum -a 256 -c -
    else
        echo "Warning: GitHub supplied no SHA-256 digest for this release." >&2
    fi
    ditto -x -k "$WORK/InjectionIII.zip" "$WORK/unpacked"
    [[ -d "$WORK/unpacked/InjectionIII.app" ]] || {
        echo "Downloaded archive has an unexpected layout." >&2; exit 1;
    }
    if [[ -w "$(dirname "$APP")" ]]; then
        ditto "$WORK/unpacked/InjectionIII.app" "$APP"
    else
        echo "Administrator approval is needed to install $APP."
        sudo ditto "$WORK/unpacked/InjectionIII.app" "$APP"
    fi
fi

[[ -f "$APP/Contents/Resources/iOSInjection.bundle/Info.plist" ]] || {
    echo "Missing iOSInjection.bundle in $APP. Use the GitHub InjectionIII release." >&2
    exit 1
}

"${RUBY[@]}" "$ROOT/scripts/setup-inject.rb" "$ROOT" "$APP"

if [[ "$RESOLVE" == 1 ]]; then
    xcodebuild -resolvePackageDependencies -project "$PROJECT" -scheme "$TARGET"
fi

cat <<EOF

Inject setup complete.

Next:
  1. Build and run the app ONCE using your existing Debug simulator workflow.
     Keep the usual Xcode build logs (do not disable the result/build log store).
  2. Save changes to ContentView.swift on this Mac.
     Look for InjectionIII/injection messages in the app's console.
  3. An edit that changes stored properties/types can still require a rebuild.

The script configured the loader to watch this checkout:
  $ROOT

On supported Apple Silicon simulators, the injected bundle can watch/recompile
without the InjectionIII GUI. If it does not connect/watch on your setup, run:
  open "$APP" --args -projectFile "$PROJECT" -addDirectory "$ROOT"
You may need the Mac graphical session to approve opening the downloaded app.
No Gatekeeper/quarantine or simulator security settings were disabled.

Only ContentView is instrumented. For each additional SwiftUI View, add:
  import Inject
  @ObserveInjection var inject
and append .enableInjection() to the view returned by its body.
EOF
