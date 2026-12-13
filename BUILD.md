# Build Edmund Notes 0.1

Use macOS 14 or later and Xcode 16.2 with Swift 6. GitHub Actions uses an Apple Silicon macOS 15 runner. The package retains the native host architecture for local builds. Intel builds remain unverified.

```sh
git switch edmund-notes-v0.1
swift package resolve
bash scripts/build-app.sh --variant adhoc
swift test
codesign --verify --deep --strict 'build/Edmund Notes.app'
open 'build/Edmund Notes.app'
```

The script assembles the Release binary, help book, license acknowledgments, resource bundles, Finder action and Quick Look extensions. It signs nested extensions before the outer bundle. No Developer ID or notarization is involved. The app retains the internal Swift target name `edmd`. The application identifier and defaults domain are `io.github.los3agentes.edmundnotes`. User resources live in `~/Library/Application Support/Edmund Notes`. The fork does not migrate or write Edmund's settings. A preference set in Notes survives subsequent builds.

## Get the disk image

Open [branch builds](https://github.com/Los3agentes/Edmund-notes/actions?query=branch%3Aedmund-notes-v0.1), select a successful **Edmund Notes experimental DMG** run and download **Edmund-Notes-arm64**. GitHub may require sign-in. Unzip the artifact and run these commands in the extracted folder.

```sh
shasum -a 256 -c Edmund-Notes.dmg.sha256
hdiutil verify Edmund-Notes.dmg
open Edmund-Notes.dmg
```

Drag Edmund Notes to Applications. Gatekeeper may block an ad-hoc build. Only open a verified build you trust. Apple has not notarized this build.

The package job runs on code pushes to the development branch and checks out the triggering commit. Manual dispatch targets the development branch when GitHub exposes the workflow. GitHub normally requires the workflow on the default branch for manual dispatch. Markdown-only pushes are skipped. No release or update feed is published. Use the Notes workflow, as the inherited production scripts target upstream distribution.

## Reproduce the editor comparison

```sh
MD_PERF_CASES='mixed/default' MD_PERF_BYTES=50000,300000 MD_PERF_REPS=3 bash scripts/bench.sh af21db1
```

Run in a checkout containing the upstream revision. The separate comparison workflow runs both revisions sequentially on one machine. The upstream harness writes medians and minima in `build/bench/{head,base}.tsv`. It creates fresh TextKit editors. It excludes Finder, app startup, the folder browser and WebKit page loading.
