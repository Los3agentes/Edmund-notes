import AppKit
import SwiftUI

struct ReadingSettingsView: View {
    @AppStorage(AppSettings.Key.renderBlankLinesAsBreaks) private var preserve = true
    @AppStorage(AppSettings.Key.readingWidth) private var width = 0.0

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Picker("Reading and export width", selection: $width) {
                Text("Match editor").tag(0.0)
                Text("Narrow (560 pt)").tag(560.0)
                Text("Standard (720 pt)").tag(720.0)
                Text("Wide (960 pt)").tag(960.0)
            }.fixedSize()
            Toggle("Preserve spacing from blank lines", isOn: $preserve)
            Text("Choose shared fonts and line height in Appearance. Press ⌘E to edit a note.")
                .foregroundStyle(.secondary)
        }
        .onChange(of: width) { refresh() }
        .onChange(of: preserve) { refresh() }
        .settingsPanePadding(help: HelpAnchor.appearance)
    }

    private func refresh() {
        for document in Document.restylableDocuments {
            document.refreshReadView(immediately: true)
        }
    }
}

struct FilesSettingsView: View {
    @AppStorage(AppSettings.Key.foldersEnabled) private var enabled = false
    @State private var needsClose = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Toggle("Experimental folder sidebar", isOn: Binding(get: { enabled }, set: { value in
                if !value && NSDocumentController.shared.documents.contains(where: { $0 is FolderDocument }) {
                    needsClose = true
                } else {
                    enabled = value
                }
            }))
            Text("Use File → Open to choose a folder. Expand a folder to list its contents. Use the sidebar context menu to show hidden files.")
            Divider()
            Text("Open Markdown files by default").font(.headline)
            Text("In Finder, select a Markdown file and press ⌘I. Under Open with, choose Edmund Notes and click Change All.")
        }
        .frame(width: 500, alignment: .leading).padding(28)
        .alert("Close folder windows before disabling the sidebar.", isPresented: $needsClose) {
            Button("OK", role: .cancel) {}
        }
    }
}
