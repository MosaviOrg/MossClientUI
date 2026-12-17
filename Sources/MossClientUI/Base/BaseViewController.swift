//
//  BaseViewController.swift
//  MossClientUI
//

import UIKit
import MossClientCore
import MossKit
import NXNavigationExtension

open class BaseViewController: UIViewController {
    deinit {
        MSLogger.info("BaseViewController deinit: \(type(of: self))")
        NotificationCenter.default.removeObserver(self)
    }

    open override func viewDidLoad() {
        super.viewDidLoad()
        setupSubviews()
        buildConstaints()
    }

    open func setupSubviews() {}

    open func buildConstaints() {}

    open func dismiss() {
        if let navigationController = navigationController {
            // If not the first in the navigation stack, pop
            if navigationController.viewControllers.first != self {
                navigationController.nx_popViewController(animated: true)
            } else {
                // First in the navigation stack (root); check whether the navigationController is presented
                if navigationController.presentingViewController != nil {
                    // The navigation controller is presented; dismiss it
                    navigationController.dismiss(animated: true, completion: nil)
                } else if presentingViewController != nil {
                    // self is presented directly (uncommon, but handled)
                    dismiss(animated: true, completion: nil)
                } else {
                    // Neither presented nor poppable; possibly inside a container such as a TabBar
                    MSLogger.debug("Cannot dismiss or pop view controller: \(type(of: self))")
                }
            }
        } else if presentingViewController != nil {
            // No navigationController, but presented
            dismiss(animated: true, completion: nil)
        } else {
            // Unable to determine how to exit
            MSLogger.debug("Cannot dismiss or pop view controller: \(type(of: self))")
        }
    }

    // MARK: Keyboard observer
    public final func addKeyboardObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardFrameWillChange(notification:)), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
    }

    public final func removeKeyboardObserver() {
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
    }

    @objc open func keyboardWillShow(notification: Notification) {}

    @objc open func keyboardWillHide(notification: Notification) {}

    @objc open func keyboardFrameWillChange(notification: Notification) {}

    // MARK: - Navigation Appearance
    open override var nx_backImage: UIImage? {
        return UIImage.clientUI("back_24")
    }
    // 16pt from the leading edge by default
    open override var nx_backImageInsets: UIEdgeInsets {
        return .init(top: 0, left: 8, bottom: 0, right: 0)
    }
    open override var nx_titleTextAttributes: [NSAttributedString.Key: Any]? {
        return [
            .font: UIFont.pingFangSemibold(ofSize: .titleLarge),
            .foregroundColor: UIColor.clientUI("text-color-secondary")!
        ]
    }
}
