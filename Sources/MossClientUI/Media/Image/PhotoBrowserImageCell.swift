//
//  PhotoBrowserImageCell.swift
//  MossClientUI
//

import UIKit
import ObjectiveC
import MossKit
import JXPhotoBrowser
import SnapKit

public class PhotoBrowserImageCell: JXPhotoBrowserImageCell {

    public var disableAllGesture = false
    public var customLongPressAction: (() -> Void)?

    public override func constructSubviews() {
        super.constructSubviews()
        setupLongPress()
    }

    private func setupLongPress() {
        longPressedAction = { [weak self] _, _ in
            guard let self else {
                return
            }
            customLongPressAction?()
        }
    }

    public override func onSingleTap(_ tap: UITapGestureRecognizer) {
        if disableAllGesture {
            return
        }
        super.onSingleTap(tap)
    }

    public override func onDoubleTap(_ tap: UITapGestureRecognizer) {
        if disableAllGesture {
            return
        }
        super.onDoubleTap(tap)
    }

    /// Bool indicates cell will dismiss or not
    public var cellPanChangeBlock: ((Bool) -> Void)?

    public override func onPan(_ pan: UIPanGestureRecognizer) {
        if disableAllGesture {
            return
        }
        super.onPan(pan)
        switch pan.state {
        case .began, .changed:
            cellPanChangeBlock?(true)
        case .ended, .cancelled:
            let isDown = pan.velocity(in: self).y > 0
            if isDown {
                cellPanChangeBlock?(true)
                // FIX: browser not dismiss if image preview is nil
                if imageView.image == nil {
                    photoBrowser?.dismiss()
                }
            } else {
                cellPanChangeBlock?(false)
            }
        default:
            cellPanChangeBlock?(false)
        }
    }
}

// MARK: - Preview Menu

extension PhotoBrowserImageCell {
    private static var previewSheetViewControllerKey: UInt8 = 0
    private var previewSheetViewController: PhotoSelectSheetViewController? {
        get {
            objc_getAssociatedObject(self, &Self.previewSheetViewControllerKey) as? PhotoSelectSheetViewController
        }
        set {
            objc_setAssociatedObject(self, &Self.previewSheetViewControllerKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    /// Configures the save and QR code menu; content handling is provided by the caller.
    public func setupDefaultPreviewMenu(handleQRCodeContent: ((String) -> Void)? = nil) {
        customLongPressAction = { [weak self] in
            guard let self else {
                return
            }
            var config = PhotoSelectSheetViewController.Configuration.default()
            config.enableSave = true
            config.enableQRCode = true
            config.handleQRCodeContent = handleQRCodeContent
            config.savedImage = imageView.image
            let sheetVC = PhotoSelectSheetViewController(config: config)
            self.previewSheetViewController = sheetVC
            viewController()?.present(sheetVC, animated: true)
        }
    }
}
