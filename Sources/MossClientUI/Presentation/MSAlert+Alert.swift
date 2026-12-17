//
//  MSAlert+Alert.swift
//  MossClientUI
//

import UIKit
import Foundation
import LEEAlert
import MossKit

extension MSAlert {
    public static var alertWidth: CGFloat {
        return min(SCREEN_WIDTH * 0.85, 360.0)
    }

    public static func dismissAlert() {
        LEEAlert.close()
    }

    public static func showSingleAlert(
        title: String,
        message: String? = nil,
        actionTitle: String? = nil,
        handler: (() -> Void)? = nil
    ) {
        let alert = LEEAlert.alert()
        let isDark = ClientUIEnvironment.isDarkInterfaceStyleProvider()
        var config = alert.config
            .leeUserInterfaceStyle(isDark ? .dark : .light)
            .leeHeaderInsets(.init(top: 20, left: 24, bottom: 20, right: 24))
            .leeCornerRadius(6.0)
            .leeMaxWidth(alertWidth)
            .leeAddTitle { label in
                label.text = title
                label.font = .pingFangSemibold(ofSize: .bodyLarge)
                label.textColor = UIColor.clientUI("text-color-primary")!
                label.textAlignment = .center
            }.leeItemInsets(.zero)
        if let message, message.count > 0 {
            config = config.leeAddContent { label in
                label.text = message
                label.font = .pingFangRegular(ofSize: .bodyLarge)
                label.textColor = UIColor.clientUI("text-color-primary")!
                label.textAlignment = .left
                label.lineBreakMode = .byCharWrapping
            }.leeItemInsets(.init(top: 16, left: 0, bottom: 0, right: 0))
        }
        config = config.leeAddAction { action in
                action.font = .pingFangSemibold(ofSize: .markLarge)
                action.titleColor = UIColor.clientUI("Brand7")!
                action.title = actionTitle ?? String.clientUI("universal_done_button")
                action.borderColor = UIColor.clientUI("bg-color-secondarycontainer-active")!
                action.borderWidth = UIDevice.onePixel
                action.height = 56.0
                action.clickBlock = {
                    if let handler {
                        handler()
                    } else {
                        LEEAlert.close()
                    }
                }
            }
        _ = config.leeShow()
    }

    public static func showAlert(
        title: String,
        message: String? = nil,
        messageTextAlignment: NSTextAlignment = .center,
        customView: UIView? = nil,
        leftActionTitle: String? = nil,
        rightActionTitle: String? = nil,
        rightActionColor: UIColor? = nil,
        leftHandler: (() -> Void)? = nil,
        rightHandler: (() -> Void)? = nil
    ) {
        let alert = LEEAlert.alert()
        let hasMessage = message?.isEmpty == false
        var headerInsetsTB = 32.0
        if hasMessage {
            headerInsetsTB = 22.0
        }
        let isDark = ClientUIEnvironment.isDarkInterfaceStyleProvider()
        var config = alert.config
            .leeUserInterfaceStyle(isDark ? .dark : .light)
            .leeHeaderInsets(.init(top: headerInsetsTB, left: 24, bottom: headerInsetsTB, right: 24))
            .leeCornerRadius(6.0)
            .leeMaxWidth(alertWidth)
            .leeAddTitle { label in
                label.text = title
                label.font = .pingFangSemibold(ofSize: .titleMedium)
                label.textColor = UIColor.clientUI("text-color-primary")!
                label.textAlignment = .center
            }.leeItemInsets(.zero)
        if hasMessage {
            config = config.leeAddContent { label in
                label.text = message
                label.font = .pingFangRegular(ofSize: .bodyMedium)
                label.textColor = UIColor.clientUI("text-color-primary")!
                label.textAlignment = messageTextAlignment
                label.lineBreakMode = .byCharWrapping
            }.leeItemInsets(.init(top: 16, left: 0, bottom: 0, right: 0))
        }
        if let customView {
            config = config.leeAddCustomView { view in
                view.view = customView
            }.leeItemInsets(.init(top: 16, left: 0, bottom: 0, right: 0))
        }
        config = config.leeAddAction { action in
            action.font = .pingFangSemibold(ofSize: .markLarge)
            action.titleColor = UIColor.clientUI("text-color-primary")!
            action.title = leftActionTitle ?? String.clientUI("universal_cancel_button")
            action.borderColor = UIColor.clientUI("bg-color-secondarycontainer-active")!
            action.borderWidth = UIDevice.onePixel
            action.height = 56.0
            action.clickBlock = {
                if let leftHandler {
                    leftHandler()
                } else {
                    LEEAlert.close()
                }
            }
        }.leeAddAction { action in
            action.font = .pingFangSemibold(ofSize: .markLarge)
            action.titleColor = rightActionColor ?? UIColor.clientUI("Brand7")!
            action.title = rightActionTitle ?? String.clientUI("universal_done_button")
            action.borderColor = UIColor.clientUI("bg-color-secondarycontainer-active")!
            action.borderWidth = UIDevice.onePixel
            action.height = 56.0
            action.numberOfLines = 2
            action.textAlignment = .center
            action.clickBlock = {
                if let rightHandler {
                    rightHandler()
                } else {
                    LEEAlert.close()
                }
            }
        }
        _ = config.leeShow()
    }
}
