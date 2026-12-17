//
//  UIControl+TestActions.swift
//  MossClientUITests
//

import UIKit

extension UIControl {
    /// Invokes every target-action registered for `event`.
    ///
    /// `sendActions(for:)` dispatches through `UIApplication.shared`, which
    /// does not exist when Swift package tests run without a host app, so
    /// the actions are silently dropped. This calls the registered selectors
    /// directly, with the control as the sender.
    func simulateActions(for event: UIControl.Event) {
        for target in allTargets {
            for action in actions(forTarget: target, forControlEvent: event) ?? [] {
                (target as NSObject).perform(NSSelectorFromString(action), with: self)
            }
        }
    }
}
