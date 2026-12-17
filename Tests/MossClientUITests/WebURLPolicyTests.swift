//
//  WebURLPolicyTests.swift
//  MossClientUITests
//

import UIKit
import XCTest
@testable import MossClientUI

final class WebURLPolicyTests: XCTestCase {

    private let externalExtensions = ["pdf", "PKPass"]

    private func decide(_ urlString: String) -> WebURLPolicy.Decision {
        WebURLPolicy.decide(urlString: urlString, externalPathExtensions: externalExtensions)
    }

    // MARK: Allowed

    func testHTTPAndHTTPSOpenInApp() throws {
        XCTAssertEqual(decide("https://example.com/page"), .openInApp(try XCTUnwrap(URL(string: "https://example.com/page"))))
        XCTAssertEqual(decide("http://example.com"), .openInApp(try XCTUnwrap(URL(string: "http://example.com"))))
        XCTAssertEqual(decide("HTTPS://Example.com/a"), .openInApp(try XCTUnwrap(URL(string: "HTTPS://Example.com/a"))))
    }

    func testWWWPrefixIsNormalizedToHTTPS() throws {
        XCTAssertEqual(decide("  www.example.com/x \n"), .openInApp(try XCTUnwrap(URL(string: "https://www.example.com/x"))))
    }

    func testExternalExtensionOverHTTPSRequiresConfirmation() throws {
        let url = try XCTUnwrap(URL(string: "https://files.example.com/doc.PDF"))
        XCTAssertEqual(decide(url.absoluteString), .openExternally(url, host: "files.example.com"))
        let pass = try XCTUnwrap(URL(string: "https://example.com/ticket.pkpass"))
        XCTAssertEqual(decide(pass.absoluteString), .openExternally(pass, host: "example.com"))
    }

    // MARK: Rejected

    func testNonHTTPSchemesAreRejected() {
        let urls = [
            "tel:+81123456789",
            "sms:+81123456789",
            "mailto:a@example.com",
            "facetime:+81123456789",
            "javascript:alert(1)",
            "file:///etc/hosts",
            "data:text/html,hi",
            "itms-services://?action=download-manifest&url=https://example.com/a.plist",
            "otherapp://open/path",
            "ftp://example.com/file"
        ]
        for urlString in urls {
            guard case .reject(.unsupportedScheme) = decide(urlString) else {
                return XCTFail("expected unsupportedScheme for \(urlString), got \(decide(urlString))")
            }
        }
    }

    func testNonHTTPSchemeWithExternalExtensionIsRejected() {
        let urls = [
            "otherapp://host/doc.pdf",
            "tel:123.pdf",
            "file:///var/mobile/doc.pdf",
            "sms://host/ticket.pkpass"
        ]
        for urlString in urls {
            guard case .reject(.unsupportedScheme) = decide(urlString) else {
                return XCTFail("expected unsupportedScheme for \(urlString), got \(decide(urlString))")
            }
        }
    }

    func testSchemelessAndHostlessURLsAreRejected() {
        guard case .reject(.unsupportedScheme(nil)) = decide("example.com/doc.pdf") else {
            return XCTFail("schemeless url should be rejected")
        }
        XCTAssertEqual(decide("https:///doc.pdf"), .reject(.missingHost))
        XCTAssertEqual(decide("http:doc.pdf"), .reject(.missingHost))
    }

    func testInvalidURLIsRejected() {
        XCTAssertEqual(decide(""), .reject(.invalidURL))
        XCTAssertEqual(decide("   "), .reject(.invalidURL))
    }
}

final class WebViewManagerExternalOpenTests: XCTestCase {

    private var previousConfirm: ((String, @escaping () -> Void) -> Void)!
    private var previousOpenURL: ((URL, @escaping (Bool) -> Void) -> Void)!
    private var previousExtensions: (() -> [String])!

    override func setUp() {
        super.setUp()
        previousConfirm = WebViewManager.confirmExternalOpen
        previousOpenURL = WebViewManager.openURL
        previousExtensions = ClientUIEnvironment.webExternalPathExtensionsProvider
        ClientUIEnvironment.webExternalPathExtensionsProvider = { ["pdf"] }
    }

    override func tearDown() {
        WebViewManager.confirmExternalOpen = previousConfirm
        WebViewManager.openURL = previousOpenURL
        ClientUIEnvironment.webExternalPathExtensionsProvider = previousExtensions
        super.tearDown()
    }

    private func present(_ urlString: String, completion: (() -> Void)? = nil) {
        let configuration = WebViewManagerConfiguration(
            fromViewController: nil,
            urlString: urlString,
            completion: completion
        )
        WebViewManager.default(configuration: configuration).presentWebView()
    }

    func testExternalLinkOpensOnlyAfterConfirmation() throws {
        var confirmedHost: String?
        var pendingConfirm: (() -> Void)?
        var openedURLs: [URL] = []
        var completionCount = 0
        WebViewManager.confirmExternalOpen = { host, onConfirm in
            confirmedHost = host
            pendingConfirm = onConfirm
        }
        WebViewManager.openURL = { url, completion in
            openedURLs.append(url)
            completion(true)
        }

        present("https://files.example.com/a.pdf") { completionCount += 1 }

        XCTAssertEqual(confirmedHost, "files.example.com")
        XCTAssertTrue(openedURLs.isEmpty, "must not leave the app before the user confirms")
        XCTAssertEqual(completionCount, 0)

        try XCTUnwrap(pendingConfirm)()

        XCTAssertEqual(openedURLs, [try XCTUnwrap(URL(string: "https://files.example.com/a.pdf"))])
        XCTAssertEqual(completionCount, 1)
    }

    func testCancelledConfirmationDoesNotOpen() {
        var openedURLs: [URL] = []
        WebViewManager.confirmExternalOpen = { _, _ in /* user cancelled: onConfirm is not called */ }
        WebViewManager.openURL = { url, completion in
            openedURLs.append(url)
            completion(true)
        }

        present("https://files.example.com/a.pdf")

        XCTAssertTrue(openedURLs.isEmpty)
    }

    func testRejectedSchemesNeverPromptOrOpen() {
        var prompted = false
        var openedURLs: [URL] = []
        WebViewManager.confirmExternalOpen = { _, _ in prompted = true }
        WebViewManager.openURL = { url, completion in
            openedURLs.append(url)
            completion(true)
        }

        for urlString in ["tel:+81123456789", "otherapp://x/doc.pdf", "javascript:alert(1)//a.pdf", "file:///tmp/a.pdf"] {
            present(urlString)
        }

        XCTAssertFalse(prompted)
        XCTAssertTrue(openedURLs.isEmpty)
    }

    func testConfirmationStringsExistInAllLocalizations() throws {
        for language in ["en", "ja", "ms", "ru", "th", "zh-Hans", "zh-Hant"] {
            let url = try XCTUnwrap(Bundle.module.url(forResource: "MossClientUI", withExtension: "strings", subdirectory: nil, localization: language))
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
            for key in ["web_open_external_title", "web_open_external_button"] {
                XCTAssertFalse(table[key, default: ""].isEmpty, "\(language) missing \(key)")
            }
            XCTAssertTrue(table["web_open_external_message", default: ""].contains("%@"), "\(language) message must contain %@")
        }
    }
}
