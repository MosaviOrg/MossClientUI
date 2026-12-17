//
//  WebURLPolicy.swift
//  MossClientUI
//

import Foundation

/// Decides how ``WebViewManager`` handles a URL: only http / https URLs with a host are allowed;
/// every other scheme (tel, sms, javascript, file, other apps' deep links, etc.) is rejected.
enum WebURLPolicy {

    enum Decision: Equatable {
        /// Open in the in-app web view
        case openInApp(URL)
        /// Open outside the app; the user must confirm the host first
        case openExternally(URL, host: String)
        /// Do not open
        case reject(RejectReason)
    }

    enum RejectReason: Equatable {
        case invalidURL
        case unsupportedScheme(String?)
        case missingHost
    }

    /// Allowed schemes. Review carefully before adding one: non-http(s) schemes launch other apps directly.
    static let allowedSchemes: Set<String> = ["http", "https"]

    static func decide(urlString: String, externalPathExtensions: [String]) -> Decision {
        let urlString = normalizedURLString(urlString)
        guard let url = URL(string: urlString) else {
            return .reject(.invalidURL)
        }
        guard let scheme = url.scheme?.lowercased(), allowedSchemes.contains(scheme) else {
            return .reject(.unsupportedScheme(url.scheme))
        }
        guard let host = url.host, !host.isEmpty else {
            return .reject(.missingHost)
        }
        let externalExtensions = Set(externalPathExtensions.map { $0.lowercased() })
        let pathExtension = url.pathExtension.lowercased()
        if !pathExtension.isEmpty, externalExtensions.contains(pathExtension) {
            return .openExternally(url, host: host)
        }
        return .openInApp(url)
    }

    static func normalizedURLString(_ urlString: String) -> String {
        let urlString = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        if urlString.lowercased().hasPrefix("www.") {
            return "https://\(urlString)"
        }
        return urlString
    }
}
