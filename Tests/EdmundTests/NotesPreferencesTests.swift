import Testing
import AppKit
import EdmundCore
@testable import edmd

@MainActor
struct NotesPreferencesTests {
    @Test func openingAndCentering() throws {
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        typealias Mode = AppSettings.OpeningMode
        #expect(Mode.resolve(in: defaults) == .reading)
        #expect(!AppDelegate.typewriterModeEnabled(defaults))
        defaults.set(true, forKey: AppDelegate.typewriterModeKey)
        #expect(AppDelegate.typewriterModeEnabled(defaults))
        for choice in [Mode.source, .live, .reading] {
            defaults.set(choice.rawValue, forKey: AppSettings.Key.openingMode)
            #expect(Mode.resolve(in: defaults) == choice)
            defaults.set(choice.rawValue, forKey: AppSettings.Key.lastMode)
            defaults.set(Mode.last.rawValue, forKey: AppSettings.Key.openingMode)
            #expect(Mode.resolve(in: defaults) == choice)
        }
        defaults.set("unknown", forKey: AppSettings.Key.lastMode)
        #expect(Mode.resolve(in: defaults) == .reading)
    }

    @Test func defaultFileOpenAndImmediateEdit() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".md")
        let original = Data("# Notes\r\n\r\nA **test** ☕\r\n".utf8)
        try original.write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }
        let type = "net.daringfireball.markdown"
        let document = try Document(contentsOf: url, ofType: type)
        document.makeWindowControllers()
        defer { document.close() }
        #expect(document.editor.viewMode == .reading)
        let old = UserDefaults.standard.object(forKey: AppSettings.Key.lastMode)
        defer { UserDefaults.standard.set(old, forKey: AppSettings.Key.lastMode) }
        document.toggleViewMode(nil)
        #expect(document.editor.viewMode != .reading)
        #expect(abs(document.editor.textContainerOrigin.y - EditorTextView.contentBaseVerticalInset) < 1)
        #expect(try document.data(ofType: type) == original)
        #expect(try Data(contentsOf: url) == original)
        #expect(!document.isDocumentEdited)
    }

    @Test func disabledFolderGate() {
        let key = AppSettings.Key.foldersEnabled
        let saved = UserDefaults.standard.object(forKey: key)
        UserDefaults.standard.removeObject(forKey: key)
        defer { UserDefaults.standard.set(saved, forKey: key) }
        #expect(!AppSettings.foldersEnabled)
        let controller = DocumentController()
        #expect(controller.documentClass(forType: FolderDocument.typeName) == nil)
        #expect(throws: CocoaError.self) {
            try FolderDocument(contentsOf: FileManager.default.temporaryDirectory,
                               ofType: FolderDocument.typeName)
        }
    }
}
