//
//  WebTransitionAnimator.swift
//  MossClientUI
//

import UIKit

class WebCustomTransitionAnimator: NSObject, UIViewControllerAnimatedTransitioning {

    var presenting: Bool

    init(presenting: Bool) {
        self.presenting = presenting
        super.init()
    }

    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        return 0.3
    }

    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        guard transitionContext.viewController(forKey: .from) != nil,
              transitionContext.viewController(forKey: .to) != nil,
              let toView = transitionContext.view(forKey: .to),
              let fromView = transitionContext.view(forKey: .from) else {
            return
        }

        let containerView = transitionContext.containerView

        if presenting {
            containerView.addSubview(toView)
            toView.frame = CGRect(x: containerView.bounds.width, y: 0, width: containerView.bounds.width, height: containerView.bounds.height)
        } else {
            containerView.addSubview(toView)
            containerView.addSubview(fromView)
        }

//        let initialFrame = presenting ? CGRect(x: containerView.bounds.width, y: 0, width: containerView.bounds.width, height: containerView.bounds.height) : fromView.frame
        let finalFrame = presenting ? fromView.frame : CGRect(x: containerView.bounds.width, y: 0, width: containerView.bounds.width, height: containerView.bounds.height)

        let animations = {
            if self.presenting {
                toView.frame = finalFrame
            } else {
                fromView.frame = finalFrame
            }
        }

        let completion: (Bool) -> Void = { _ in
            let transitionCancelled = transitionContext.transitionWasCancelled
            if !self.presenting && !transitionCancelled {
                fromView.removeFromSuperview()
            }
            transitionContext.completeTransition(!transitionCancelled)
        }

        UIView.animate(withDuration: transitionDuration(using: transitionContext), animations: animations, completion: completion)
    }
}

class WebPresentTransitionAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        return 0.3 // Set the animation duration
    }

    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        guard transitionContext.viewController(forKey: .from) != nil,
              let toVC = transitionContext.viewController(forKey: .to) else {
            return
        }

        let containerView = transitionContext.containerView
        let finalFrame = transitionContext.finalFrame(for: toVC)

        // Set the initial position
        toVC.view.frame = finalFrame.offsetBy(dx: finalFrame.width, dy: 0)
        containerView.addSubview(toVC.view)

        // Run the animation
        UIView.animate(withDuration: transitionDuration(using: transitionContext), animations: {
            toVC.view.frame = finalFrame
        }, completion: { _ in
            transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
        })
    }
}

class WebDismissTransitionAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        return 0.3 // Set the animation duration
    }

    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        guard let fromVC = transitionContext.viewController(forKey: .from),
              let toVC = transitionContext.viewController(forKey: .to) else {
            return
        }

        let containerView = transitionContext.containerView
        let finalFrame = transitionContext.finalFrame(for: fromVC)

        // Set the final position
        toVC.view.frame = finalFrame.offsetBy(dx: -finalFrame.width, dy: 0)
        containerView.addSubview(toVC.view)
        containerView.sendSubviewToBack(toVC.view)

        // Run the animation
        UIView.animate(withDuration: transitionDuration(using: transitionContext), animations: {
            fromVC.view.frame = finalFrame.offsetBy(dx: finalFrame.width, dy: 0)
        }, completion: { _ in
            transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
        })
    }
}
