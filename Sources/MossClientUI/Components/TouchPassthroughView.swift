//
//  TouchPassthroughView.swift
//  MossClientUI
//

import UIKit

open class TouchPassthroughView: UIView {
    public var allowsTouchPassthrough: Bool = true
    public var touchBlock: (() -> Void)?
    open override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        // Get the view at the touch point
        let hitView = super.hitTest(point, with: event)

        // If the touch point is on this view, return nil so the touch event passes through to the underlying view
        if hitView === self && allowsTouchPassthrough {
            touchBlock?()
            return nil
        }

        // Otherwise, return the view at the touch point
        return hitView
    }
}
