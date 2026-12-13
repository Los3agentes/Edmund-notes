import Testing
import Foundation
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
}
