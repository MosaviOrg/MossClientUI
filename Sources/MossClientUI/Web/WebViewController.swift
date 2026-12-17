//
//  WebViewController.swift
//  MossClientUI
//

import UIKit
import MossClientCore
import MossKit
import MossWebKit
import NXNavigationExtension

open class WebViewController: MossWebViewController {

    // MARK: Life cycle
    open override func viewDidLoad() {
        super.viewDidLoad()

        progressTintColor = UIColor.clientUI("Brand7")!
        updateNavigationItems()
    }

    open override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateNavigationItems()
    }

    open override func updateNavigationItems() {
        super.updateNavigationItems()
        var textAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.pingFangRegular(ofSize: .titleMedium)
        ]
        if traitCollection.userInterfaceStyle == .dark {
            closeItem.tintColor = UIColor.clientUI("White_100")!
            backItem.tintColor = UIColor.clientUI("White_100")!
            textAttributes[.foregroundColor] = UIColor.clientUI("White_100")!
        } else {
            backItem.tintColor = UIColor.clientUI("Black_100")!
            closeItem.tintColor = UIColor.clientUI("Black_100")!
            textAttributes[.foregroundColor] = UIColor.clientUI("Black_100")!
        }
        navigationController?.navigationBar.titleTextAttributes = textAttributes
    }

    // MARK: Action
    @objc private func moreAction() {
        MSLogger.info("MossWebViewController click more")
    }
}

extension WebViewController {
    open override var nx_navigationBarBackgroundColor: UIColor? {
        return UIColor.clientUI("bg-color-container")!
    }
}
