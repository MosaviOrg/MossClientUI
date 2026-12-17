//
//  BaseViewController+Loading.swift
//  MossClientUI
//

import UIKit
import ObjectiveC

// MARK: - Loading

extension BaseViewController {
    private static var loadingViewKey: UInt8 = 0

    private var loadingView: MSAlert? {
        get {
            return objc_getAssociatedObject(self, &Self.loadingViewKey) as? MSAlert
        }
        set {
            objc_setAssociatedObject(self, &Self.loadingViewKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    public func beginLoading(
        from: UIViewController? = nil,
        title: String? = nil,
        desc: String? = nil
    ) {
        guard loadingView == nil else { return }
        let viewController = from ?? self
        loadingView = MSAlert.loadingToast(from: viewController, title: title, desc: desc)
        loadingView?.presentAlert()
    }

    public func endLoading() {
        loadingView?.dismissAlert()
        loadingView = nil
    }
}
