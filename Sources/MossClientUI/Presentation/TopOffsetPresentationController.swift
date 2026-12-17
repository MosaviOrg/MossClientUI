//
//  TopOffsetPresentationController.swift
//  MossClientUI
//

import UIKit
import MossKit

/// Customizes the offset from the top after the controller is presented
/// The default offset is the safe area height + navigation bar height
open class TopOffsetPresentationController: UIPresentationController {
    /// Offset from the top
    open var topOffset: CGFloat {
        SAFE_AREA_INSETS.top + NAVI_BAR_HEIGHT
    }

    /// Whether the user can tap the background dimming view to dismiss the presentation.
    public var allowsDismissOnDimmingViewTap = true

    /// Background dimming view
    private var dimmingView: UIView?

    open override var frameOfPresentedViewInContainerView: CGRect {
        guard let containerView = containerView else { return .zero }
        let containerBounds = containerView.bounds
        let height = containerBounds.height - topOffset
        return CGRect(x: 0, y: topOffset, width: containerBounds.width, height: height)
    }

    open override func presentationTransitionWillBegin() {
        super.presentationTransitionWillBegin()

        // Add the background dimming view
        let _dimmingView = UIView(frame: containerView?.bounds ?? .zero)
        dimmingView = _dimmingView
        _dimmingView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        _dimmingView.alpha = 0
        containerView?.insertSubview(_dimmingView, at: 0)

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dimmingViewTapped))
        _dimmingView.addGestureRecognizer(tapGesture)

        presentedViewController.transitionCoordinator?.animate { _ in
            self.dimmingView?.alpha = 1
        } completion: { _ in
            self.dimmingView?.alpha = 1
        }
    }

    open override func dismissalTransitionWillBegin() {
        super.dismissalTransitionWillBegin()
        presentedViewController.transitionCoordinator?.animate { _ in
            self.dimmingView?.alpha = 0
        } completion: { _ in
            self.dimmingView?.removeFromSuperview()
        }
    }

    @objc private func dimmingViewTapped() {
        guard allowsDismissOnDimmingViewTap else {
            return
        }
        presentedViewController.dismiss(animated: true, completion: nil)
    }
}
