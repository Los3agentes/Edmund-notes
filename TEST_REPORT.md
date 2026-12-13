# Edmund Notes 0.1 verification

## Architecture and baseline

Inspected development base `a394af5`, a specification on top of Edmund 0.9.0 (`af21db1`). Linux lacked Xcode, AppKit and Swift. Native checks use GitHub Actions.

- `DocumentController` routes files to `NSDocument`. `Document` adopts pending UTF-8 content before choosing the opening mode. New unsaved windows keep an editor. Folder reattachment preserves each editor's state.
- Live Preview and Source share `EditorTextView` and TextKit 2. Reading uses the existing lazy `ReadModeWebView`, HTML renderer and source-line scroll anchors. No parser or on-disk format change.
- The scroll view and web view pin to the same container below the toolbar. The existing top inset and HTML body padding are both 18. The format and find bars have separate content insets. Typewriter Mode previously defaulted on at startup and during settings refresh. In `EditorTextView+ContentWidth` this reserves half the visible height above line one. The origin override assigns that space to the top. Opt-in centering keeps heading styles, bottom overscroll and anchor restoration intact.
- `ThemeStore` loads Codable General, Syntax and Font themes from resources and user overrides. New optional fields are `windowFill`, `barFill`, `sidebarFill` and `glass`. Existing SwiftUI panes use AppStorage and AppSettings in an AppKit toolbar. The code keeps system appearance matching and uses Glass CHROMA for dark windows by default.
- Folder windows use lazy FolderItem children and FSEvents for loaded folders. The controller gates folder type resolution, class lookup and bookmark restoration. Open panels exclude directories by default. Filter changes inspect immediate names only. No new search service, index, or dependency.
- Upstream used SwiftPM, scripts/build-app.sh, main/PR CI, a tag release workflow and Sparkle with an upstream appcast. The Notes workflow uses ad-hoc signing, removes the Sparkle dependency and feed, and uploads a branch artifact. Do not use inherited release tooling for this fork.

## Verification history

The first [macOS run](https://github.com/Los3agentes/Edmund-notes/actions/runs/49122466309) built Release at `ac18fef`. Three of 2,061 tests failed. Log and Mermaid tests still expected upstream paths. The crash report link still targeted upstream. Commits `c2cda5f` and `74819de` addressed these findings.

Local checks include `bash -n scripts/build-app.sh`, bundle and theme parsing, and `git diff --check`.

## Manual verification still required

- Open empty, paragraph-first, heading-first and large Markdown files from Finder. Check each opening preference after relaunch and the first visible reader frame. Switch at the top and mid-document with ⌘E. Confirm headings, tables, code, math, blank lines and scroll positions on a real display. Check Typewriter Mode separately.
- Switch dark and light appearance, edit and round-trip custom JSON, test increased contrast and reduced transparency, and check Settings at small screen sizes. The pinned Xcode 16.2 build uses AppKit materials. The macOS 26 toolbar grouping path requires an SDK 26 build and a macOS 26 device.
- Trace filesystem activity with folders disabled. Enable the explorer, expand a nested folder, open one file and check a cloud-backed folder for downloads. Close all folder windows before switching it off.
- Verify Gatekeeper behavior, drag installation, coexistence with original Edmund, independent defaults, existing document associations and Intel compatibility.
- Measure cold launch, time to first rendered page, idle CPU and resident memory including WebKit processes, and disabled-sidebar overhead against upstream with equivalent settings on one physical Mac. A short CI launch sample is not an idle benchmark.
