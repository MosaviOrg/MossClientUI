//
//  MSSheet+Copy.swift
//  MossClientUI
//

import UIKit
import MossKit

extension MSSheet {
    /// Shows debug information and allows copying full content that differs from what is displayed.
    public static func showDebugCopySheet(title: String?, message: String?, copyMessage: String? = nil) {
        let title = title
        let alert = UIAlertController(title: title, message: nil, preferredStyle: .actionSheet)
        if let msg = message {
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.alignment = .left
            let attributedMessage = NSAttributedString(
                string: msg,
                attributes: [
                    .paragraphStyle: paragraphStyle,
                    .font: UIFont.systemFont(ofSize: 14)
                ]
            )
            alert.setValue(attributedMessage, forKey: "attributedMessage")
        }
        let cancelAction = UIAlertAction(title: "OK", style: .cancel, handler: nil)
        let copyAction = UIAlertAction(title: "Copy", style: .default) { _ in
            UIPasteboard.general.string = copyMessage ?? message
        }
        alert.addAction(cancelAction)
        alert.addAction(copyAction)
        Responder.topViewController?.present(alert, animated: true, completion: nil)
    }
}
