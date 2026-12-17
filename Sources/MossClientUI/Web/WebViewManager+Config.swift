//
//  WebViewManager+Config.swift
//  MossClientUI
//

import MossKit

public struct WebViewManagerConfiguration {

    /// default is ``Responder``.topViewController
    public var fromViewController: UIViewController?
    public var urlString: String?
    public var completion: (() -> Void)?

    public init(
        fromViewController: UIViewController? = nil,
        urlString: String? = nil,
        completion: (() -> Void)? = nil
    ) {
        self.fromViewController = fromViewController
        self.urlString = urlString
        self.completion = completion
    }

    public static func `default`() -> Self {
        var configuration = WebViewManagerConfiguration()
        configuration.fromViewController = Responder.topViewController
        return configuration
    }
}
