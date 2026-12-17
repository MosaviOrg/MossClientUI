//
//  MediaPreviewMigrationTests.swift
//  MossClientUITests
//

import UIKit
import XCTest
@testable import MossClientUI

private struct PreviewItem: ImagePreviewItem, VideoPreviewItem {
    let originalImageExist = true
    let previewURL: URL? = nil
    let previewPlaceholder: UIImage? = nil
    let fullImageURL: URL? = nil
    let fullImageCacheExists = false
    let saveImageCachePath: String? = nil
    let previewCoverURL: URL? = nil
    let localFileExists = false
    let localPathURL: URL? = nil
    let videoPlayURL: URL? = nil
    let videoSize = CGSize.zero
}

private final class CacheViewDelegate: VideoCacheViewDelegate {
    private(set) var closeCount = 0

    func cacheViewDidClose() {
        closeCount += 1
    }
}

final class MediaPreviewMigrationTests: XCTestCase {
    @MainActor
    func testPreviewInitialIndexAllowsHostOverrideBeforeViewLoads() {
        let item = PreviewItem()
        let previews: [MSPhotoBrowser] = [
            ImagePreviewViewController(initIndex: 2, mediaData: [item, item, item]),
            VideoPreviewViewController(initIndex: 2, mediaData: [item, item, item])
        ]

        for preview in previews {
            XCTAssertEqual(preview.pageIndex, 2)
            XCTAssertFalse(preview.isViewLoaded)

            preview.pageIndex = 1
            XCTAssertEqual(preview.pageIndex, 1)
            XCTAssertFalse(preview.isViewLoaded)
        }
    }

    @MainActor
    func testImageLongPressUsesHostActionWithoutChangingGestureSwitch() {
        let cell = PhotoBrowserImageCell(frame: .zero)
        var actionCount = 0
        cell.disableAllGesture = true
        cell.customLongPressAction = {
            actionCount += 1
        }

        cell.longPressedAction?(cell, UILongPressGestureRecognizer())

        // The original toggle only affects single tap, double tap and drag, and does not block the long-press menu.
        XCTAssertEqual(actionCount, 1)
    }

    @MainActor
    func testPreviewControlsLoadImagesFromPackageResources() {
        let videoCell = PhotoBrowserVideoCell(frame: .zero)
        let imagePreview = ImagePreviewViewController(initIndex: 0, mediaData: [])
        let cacheView = VideoCacheView()

        XCTAssertNotNil(videoCell.playIcon.image)
        XCTAssertNotNil(videoCell.closeButton.image)
        XCTAssertNotNil(imagePreview.downloadButton.image)
        XCTAssertNotNil(imagePreview.originalButton.configuration?.image)
        XCTAssertNotNil(cacheView.closeButton.image)
        for name in ["Brand7", "Black_70", "Black_50", "Black_100", "White_55", "text-color-primary", "bg-color-secondarycontainer-active"] {
            XCTAssertNotNil(UIColor.clientUI(name), name)
        }
    }

    @MainActor
    func testCacheViewKeepsByteFormattingAndClosesOnlyOnce() {
        let view = VideoCacheView()
        let delegate = CacheViewDelegate()
        view.delegate = delegate
        view.updateProgress(loadedLength: 5_000_000, totalLength: 10_000_000)

        XCTAssertEqual(view.progressLabel.text, "5.0 M / 10.0 M")
        XCTAssertEqual(view.videoCacheProgress, 50)
        view.closeButton.simulateActions(for: .touchUpInside)
        view.closeButton.simulateActions(for: .touchUpInside)
        XCTAssertEqual(delegate.closeCount, 1)
        XCTAssertNil(view.delegate)
    }

    @MainActor
    func testAlertUsesExplicitWindowAndRemovesItsViewOnDismiss() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        let configuration = MSAlertConfiguration.default().setHostWindow(window).setDuration(0)
        let alert = MSAlert(with: configuration)
        let originalCount = window.subviews.count

        alert.presentAlert()
        XCTAssertEqual(window.subviews.count, originalCount + 1)
        alert.dismissAlert()
        XCTAssertEqual(window.subviews.count, originalCount)
    }

    func testMissingImageFileReportsFailureOnMainThread() {
        let completed = expectation(description: "Nonexistent image file returns failure")
        let path = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).path

        UIImage.saveLocalImageToPhotosAlbum(imageFilePath: path) { success, error in
            XCTAssertTrue(Thread.isMainThread)
            XCTAssertFalse(success)
            XCTAssertNil(error)
            completed.fulfill()
        }

        wait(for: [completed], timeout: 1)
    }

    @MainActor
    func testSDKLocalizationFollowsCurrentLanguageWithoutCachingIt() {
        let previousProvider = ClientUIEnvironment.languageCodeProvider
        defer {
            ClientUIEnvironment.languageCodeProvider = previousProvider
        }
        var language = "en"
        ClientUIEnvironment.languageCodeProvider = { language }
        let english = String.clientUI("toast_copy_success")
        XCTAssertNotEqual(english, "toast_copy_success")

        language = "ja"
        let japanese = String.clientUI("toast_copy_success")
        XCTAssertNotEqual(japanese, english)
        XCTAssertNotEqual(japanese, "toast_copy_success")

        language = "en-US"
        XCTAssertEqual(String.clientUI("toast_copy_success"), english)
        language = "unsupported"
        XCTAssertEqual(String.clientUI("toast_copy_success"), english)
    }

    func testSDKContainsOnlyComponentTranslationsInAllExistingLanguages() throws {
        let keys: Set<String> = [
            "image_preview_full_photo", "image_preview_title", "image_preview_image_save_failed", "image_preview_image_saved",
            "toast_copy_success", "toast_network_error", "universal_cancel_button", "universal_done_button",
            "universal_loading", "universal_shared_success_toast", "universal_search",
            "universal_disclaimer_third_party_service_popup_noshow_again",
            "gender_selection_title", "gender_option_he", "gender_option_she", "universal_save_button",
            "media_upload_camera", "media_upload_album", "image_preview_save_photo", "image_preview_qr_code",
            "system_popup_camera_title", "system_popup_camera_desc", "system_popup_microphone_title",
            "system_popup_microphone_desc", "system_popup_set",
            "web_open_external_title", "web_open_external_message", "web_open_external_button"
        ]
        for language in ["en", "ja", "zh-Hans", "zh-Hant", "ms", "ru", "th"] {
            let url = try XCTUnwrap(Bundle.module.url(forResource: "MossClientUI", withExtension: "strings", subdirectory: nil, localization: language))
            let data = try Data(contentsOf: url)
            let translations = try XCTUnwrap(try PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: String])
            XCTAssertEqual(Set(translations.keys), keys, language)
            for key in ["system_popup_camera_title", "system_popup_microphone_title"] {
                let title = try XCTUnwrap(translations[key])
                XCTAssertFalse(title.localizedCaseInsensitiveContains("Mosavi"), "\(language): \(key)")
            }
        }
    }

    @MainActor
    func testToastImagesLoadFromSDKForBothInterfaceStyles() throws {
        for name in ["toast_success", "toast_error", "toast_earpiece", "toast_speaker"] {
            let image = try XCTUnwrap(UIImage.clientUI(name))
            let asset = try XCTUnwrap(image.imageAsset)
            for style in [UIUserInterfaceStyle.light, .dark] {
                let variant = asset.image(with: UITraitCollection(userInterfaceStyle: style))
                XCTAssertGreaterThan(variant.size.width, 0, name)
                XCTAssertGreaterThan(variant.size.height, 0, name)
            }
        }
    }
}
