//
//  WebViewManager.swift
//  MossClientUI
//

import UIKit
import MossClientCore
import MossKit

/// WebView manager class
/// - Note: WebViewManager will not refer webview controller
public class WebViewManager: NSObject {
    // MARL Init
    public static func `default`(configuration: WebViewManagerConfiguration? = nil) -> Self {
        if let configuration {
            let manager = Self.init(with: configuration)
            return manager
        }
        return Self.init(with: WebViewManagerConfiguration.default())
    }

    private let configuration: WebViewManagerConfiguration
    public required init(with configuration: WebViewManagerConfiguration) {
        self.configuration = configuration
    }

    // MARK: Public

    /// Present webView navigation controller
    /// - Note: Only http / https URLs with a host are handled; every other scheme is rejected.
    ///   Links that must open outside the app first ask the user to confirm the target host.
    public func presentWebView() {
        guard let originalURLString = configuration.urlString else {
            MSLogger.error("WebViewManager presentWebView but no urlString", category: .webview)
            return
        }
        let decision = WebURLPolicy.decide(
            urlString: originalURLString,
            externalPathExtensions: ClientUIEnvironment.webExternalPathExtensionsProvider()
        )
        switch decision {
        case .reject(let reason):
            MSLogger.error("WebViewManager presentWebView rejected url: \(reason)", category: .webview)
        case .openExternally(let url, let host):
            openExternally(url, host: host)
        case .openInApp(let url):
            presentInApp(urlString: url.absoluteString)
        }
    }

    // MARK: Hooks (replaceable in unit tests)

    /// Confirmation shown before leaving the app. Arguments: target host and confirm callback.
    /// The confirm callback is not called when the user cancels.
    static var confirmExternalOpen: (_ host: String, _ onConfirm: @escaping () -> Void) -> Void = { host, onConfirm in
        MSAlert.showAlert(
            title: String.clientUI("web_open_external_title"),
            message: String(format: String.clientUI("web_open_external_message"), host),
            rightActionTitle: String.clientUI("web_open_external_button"),
            leftHandler: {
                MSAlert.dismissAlert()
            },
            rightHandler: {
                MSAlert.dismissAlert()
                onConfirm()
            }
        )
    }

    /// Hands the external URL to the system
    static var openURL: (_ url: URL, _ completion: @escaping (Bool) -> Void) -> Void = { url, completion in
        UIApplication.shared.open(url, options: [:], completionHandler: completion)
    }
}

private extension WebViewManager {
    func openExternally(_ url: URL, host: String) {
        let completion = configuration.completion
        Self.confirmExternalOpen(host) {
            Self.openURL(url) { _ in
                completion?()
            }
        }
    }

    func presentInApp(urlString: String) {
        let webVC = WebViewController(urlString: urlString)
        guard let webVC else { return }
        let webNav = WebNavigationController(rootViewController: webVC)
        webNav.modalPresentationStyle = .fullScreen
        guard let fromViewController = configuration.fromViewController else {
            MSLogger.error("WebViewManager presentWebView but no fromViewController", category: .webview)
            return
        }
        fromViewController.present(webNav, animated: true, completion: configuration.completion)
    }
}
