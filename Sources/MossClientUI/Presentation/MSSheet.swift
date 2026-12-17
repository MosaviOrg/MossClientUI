//
//  MSSheet.swift
//  MossClientUI
//

import UIKit
import Foundation
import SheetViewController
import SnapKit
import MossKit

public struct MSSheetConfiguration {
    public var fromViewController: UIViewController?
    public var titleText: String = ""
    public var messageText: String = ""
    public var redButtonText: String = ""
    public var redButtonAction: (() -> Void)?
    public var didCloseAction: (() -> Void)?

    public var extraView: UIView?

    public init(
        fromViewController: UIViewController? = nil,
        titleText: String = "",
        messageText: String = "",
        redButtonText: String = "",
        redButtonAction: (() -> Void)? = nil,
        didCloseAction: (() -> Void)? = nil,
        extraView: UIView? = nil
    ) {
        self.fromViewController = fromViewController
        self.titleText = titleText
        self.messageText = messageText
        self.redButtonText = redButtonText
        self.redButtonAction = redButtonAction
        self.didCloseAction = didCloseAction
        self.extraView = extraView
    }

    public static func `default`() -> Self {
        var configuration = MSSheetConfiguration()
        configuration.fromViewController = Responder.topViewController
        return configuration
    }
}

public class MSSheet {
    public static func showSheet(config: MSSheetConfiguration) {
        let sheet = SheetViewController.init(with: config.titleText, message: config.messageText, alignmentType: .bottom, actionType: .inner) { configuration in
            configuration.outerSpacing = .zero
            configuration.outerHeaderTopSpacing = 10
            configuration.innerHeaderSpacing = .init(width: 16, height: 12)
            configuration.innerActionSpacing = .init(width: 0, height: SAFE_AREA_INSETS.bottom + 8)

            configuration.headerSeparatorLineShowed = true
            configuration.backgroundColor = UIColor.clientUI("bg-color-bottom-container")!
            configuration.actionBackgroundColor = UIColor.clientUI("bg-color-bottom-container")!
            configuration.separatorColor = UIColor.clientUI("bg-color-bottom-background")!
            configuration.actionTextColor = UIColor.clientUI("text-color-primary")!
            configuration.headerTextColor = UIColor.clientUI("text-color-placeholder")!
            configuration.messageTextColor = UIColor.clientUI("text-color-placeholder")!
            configuration.headerTextAlignment = .center
            configuration.messageTextAlignment = .center
            return configuration
        }
        config.fromViewController?.present(sheet, animated: true)
        if let extraView = config.extraView {
            sheet.addView(extraView)
            extraView.snp.makeConstraints { make in
                make.height.equalTo(extraView.height)
            }
        }
        if !isEmptyString(config.redButtonText) {
            let redButtonAction = config.redButtonAction
            sheet.addItemView(title: config.redButtonText,
                              titleColor: UIColor.clientUI("Error6")!) {
                redButtonAction?()
            }
        }
        sheet.addSeparatorView()
        sheet.addCancelItemView()
        let didCloseAction = config.didCloseAction
        sheet.didClose = {
            didCloseAction?()
        }
    }

    @discardableResult
    public static func showSheetWithoutTitle(
        from fromViewController: UIViewController? = Responder.topViewController,
        build: (SheetController) -> Void
    ) -> SheetController {
        let sheet = makeSheetWithoutTitle()
        fromViewController?.present(sheet, animated: true)
        build(sheet)
        return sheet
    }

    private static func makeSheetWithoutTitle() -> SheetController {
        let sheet = SheetViewController.init(with: "", message: "", alignmentType: .bottom, actionType: .inner) { configuration in
            configuration.outerSpacing = .zero
            configuration.outerHeaderTopSpacing = 10
            configuration.innerHeaderSpacing = .init(width: 16, height: 0)
            configuration.innerActionSpacing = .init(width: 0, height: SAFE_AREA_INSETS.bottom + 8)

            configuration.headerSeparatorLineShowed = false
            configuration.backgroundColor = UIColor.clientUI("bg-color-bottom-container")!
            configuration.actionBackgroundColor = UIColor.clientUI("bg-color-bottom-container")!
            configuration.separatorColor = UIColor.clientUI("bg-color-bottom-background")!
            configuration.actionTextColor = UIColor.clientUI("text-color-primary")!
            configuration.headerTextColor = UIColor.clientUI("text-color-placeholder")!
            configuration.messageTextColor = UIColor.clientUI("text-color-placeholder")!
            configuration.headerTextAlignment = .center
            configuration.messageTextAlignment = .center
            return configuration
        }
        return sheet
    }
}

public extension SheetController {
    func addItemView(
        title: String,
        titleColor: UIColor? = nil,
        dismissAnimated: Bool = true,
        actionBlock: @escaping () -> Void
    ) {
        let sheetItem = SheetItemActionView.make(
            with: title,
            titleColor: titleColor ?? UIColor.clientUI("text-color-primary")!,
            image: nil,
            imageColor: nil) { [weak self] _ in
                self?.dismiss(animated: dismissAnimated, completion: {
                    actionBlock()
                })
            }

        self.addRow(actionView: sheetItem)
    }

    func addSeparatorView() {
        let separatorView = UIView()
        separatorView.backgroundColor = UIColor.clientUI("bg-color-bottom-background")!
        separatorView.snp.makeConstraints { make in
            make.height.equalTo(8)
        }
        self.addView(separatorView)
    }

    func addCancelItemView(actionBlock: (() -> Void)? = nil) {
        self.setCancelButton(title: String.clientUI("universal_cancel_button")) {
            actionBlock?()
        }
    }
}
