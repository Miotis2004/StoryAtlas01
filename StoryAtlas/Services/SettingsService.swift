import Foundation
import Observation
import SwiftUI

/// Persistent, observable application settings.
/// Persisted to UserDefaults with keys prefixed `storyatlas.settings.`.
@Observable
final class Settings {
    enum Appearance: String, Codable, CaseIterable, Identifiable {
        case auto
        case light
        case dark

        var id: String { rawValue }

        var title: String {
            switch self {
            case .auto: return "Auto"
            case .light: return "Light"
            case .dark: return "Dark"
            }
        }

        var colorScheme: ColorScheme? {
            switch self {
            case .auto: return nil
            case .light: return .light
            case .dark: return .dark
            }
        }
    }

    static let keyPrefix = "storyatlas.settings."

    var appearance: Appearance {
        didSet { save() }
    }
    var manuscriptFontSize: Int {
        didSet { save() }
    }
    var defaultSceneStatus: SceneStatus {
        didSet { save() }
    }
    var showWordCounts: Bool {
        didSet { save() }
    }

    private init() {
        appearance = .auto
        manuscriptFontSize = 16
        defaultSceneStatus = .draft
        showWordCounts = true
    }

    static func load() -> Settings {
        let settings = Settings()
        let defaults = UserDefaults.standard

        if let raw = defaults.string(forKey: keyPrefix + "appearance"),
           let value = Appearance(rawValue: raw) {
            settings.appearance = value
        }
        if defaults.object(forKey: keyPrefix + "manuscriptFontSize") != nil {
            let stored = defaults.integer(forKey: keyPrefix + "manuscriptFontSize")
            settings.manuscriptFontSize = min(24, max(12, stored))
        }
        if let raw = defaults.string(forKey: keyPrefix + "defaultSceneStatus"),
           let value = SceneStatus(rawValue: raw) {
            settings.defaultSceneStatus = value
        }
        if defaults.object(forKey: keyPrefix + "showWordCounts") != nil {
            settings.showWordCounts = defaults.bool(forKey: keyPrefix + "showWordCounts")
        }
        return settings
    }

    private func save() {
        let defaults = UserDefaults.standard
        defaults.set(appearance.rawValue, forKey: Self.keyPrefix + "appearance")
        defaults.set(manuscriptFontSize, forKey: Self.keyPrefix + "manuscriptFontSize")
        defaults.set(defaultSceneStatus.rawValue, forKey: Self.keyPrefix + "defaultSceneStatus")
        defaults.set(showWordCounts, forKey: Self.keyPrefix + "showWordCounts")
    }
}
