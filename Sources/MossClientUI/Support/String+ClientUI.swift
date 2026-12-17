//
//  String+ClientUI.swift
//  MossClientUI
//

import Foundation

extension String {
    /// Reads the SDK's own translation resources without accessing the host's string tables.
    static func clientUI(_ key: String) -> String {
        let localizations = Bundle.preferredLocalizations(
            from: Bundle.module.localizations,
            forPreferences: [ClientUIEnvironment.languageCodeProvider(), "en"]
        )
        let localization = localizations.first ?? "en"
        let url = Bundle.module.url(forResource: "MossClientUI", withExtension: "strings", subdirectory: nil, localization: localization)!
        // Crowdin globally swizzles Bundle.localizedString; read the SDK string table directly to avoid falling back to host translations.
        let data = try! Data(contentsOf: url)
        let translations = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil) as! [String: String]
        return translations[key] ?? key
    }
}
