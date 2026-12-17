//
//  ClientUIEnvironment.swift
//  MossClientUI
//

import UIKit

/// Host environment configuration for the shared UI.
public enum ClientUIEnvironment {

    /// Reads the current dark mode state on each use; falls back to UIKit's current appearance when no host is configured.
    public static var isDarkInterfaceStyleProvider: () -> Bool = {
        UITraitCollection.current.userInterfaceStyle == .dark
    }

    /// Only reads the language selected by the host; translations are always read from the SDK's own resources.
    public static var languageCodeProvider: () -> String = {
        Bundle.module.preferredLocalizations.first ?? "en"
    }

    /// Reads the extensions that should open in an external browser each time a web page is opened; uses the built-in page when not configured.
    public static var webExternalPathExtensionsProvider: () -> [String] = { [] }

    /// Checks the host's business conditions before each photo capture; allows the capture flow to continue when not configured.
    public static var canOpenCamera: () -> Bool = { true }
}
