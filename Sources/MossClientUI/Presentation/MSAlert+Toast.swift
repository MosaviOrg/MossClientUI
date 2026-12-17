//
//  MSAlert+Toast.swift
//  MossClientUI
//

import UIKit
import SwiftUI
import Foundation
import MossKit

extension MSAlert {
    public static func showSaveSuccessToast(from: UIViewController? = nil) {
        showDoneToast(from: from, title: String.clientUI("image_preview_image_saved"))
    }

    public static func showShareSuccessToast(from: UIViewController? = nil) {
        showDoneToast(from: from, title: String.clientUI("universal_shared_success_toast"))
    }

    public static func showNetworkErrorToast(from: UIViewController? = nil) {
        showToast(from: from, title: String.clientUI("toast_network_error"))
    }

    public static func showSaveFailedToast(from: UIViewController? = nil) {
        showToast(from: from, title: String.clientUI("image_preview_image_save_failed"))
    }

    public static func showCopiedToast(from: UIViewController? = nil) {
        showToast(from: from, title: String.clientUI("toast_copy_success"))
    }

    public static func showDoneToast(from: UIViewController? = nil, title: String? = nil) {
        showToast(from: from, title: title ?? String.clientUI("universal_done_button"), imageName: "toast_success")
    }

    public static func showErrorToast(from: UIViewController? = nil, title: String?) {
        showToast(from: from, title: title ?? String.clientUI("toast_network_error"), imageName: "toast_error")
    }

    public static func showToast(from: UIViewController? = nil, title: String, imageName: String? = nil) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async {
                showToast(from: from, title: title, imageName: imageName)
            }
            return
        }
        let fromVC = from ?? Responder.topViewController
        if let fromVC {
            var config = MSAlertConfiguration.default()
            config = config.setFrom(fromVC)
            config = config.setTapToDismiss(true)
            config = config.setTitle(title)
            if let imageName {
                config = config.setAlertType(.image(imageName, Color("White_100", bundle: .module)))
            }
            let alert = MSAlert(with: config)
            alert.presentAlert()
        }
    }

    public static func loadingToast(
        from: UIViewController? = nil,
        title: String? = nil,
        desc: String? = nil
    ) -> MSAlert {
        let title = title ?? String.clientUI("universal_loading")
        var config = MSAlertConfiguration.loadingConfig.setTitle(title).setSubTitle(desc)
        if let fromVC = from ?? Responder.topViewController {
            config = config.setFrom(fromVC)
        }
        return MSAlert(with: config)
    }
}
