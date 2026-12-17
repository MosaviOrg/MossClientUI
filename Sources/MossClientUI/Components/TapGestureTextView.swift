//
//  TapGestureTextView.swift
//  MossClientUI
//

import UIKit

open class TapGestureTextView: UITextView, UIGestureRecognizerDelegate {
    /// Passes the tap location to the caller without taking over text selection or subsequent tap behavior.
    public var singleTapGestureAction: ((CGPoint) -> Void)?

    private var singleTapGesture: UITapGestureRecognizer!

    public override init(frame: CGRect, textContainer: NSTextContainer?) {
        super.init(frame: frame, textContainer: textContainer)
        setupSingleTapGesture()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupSingleTapGesture()
    }

    private func setupSingleTapGesture() {
        singleTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleSingleTap(_:)))
        singleTapGesture.numberOfTapsRequired = 1
        singleTapGesture.delegate = self
        singleTapGesture.cancelsTouchesInView = false
        self.addGestureRecognizer(singleTapGesture)
    }

    @objc private func handleSingleTap(_ gesture: UITapGestureRecognizer) {
        singleTapGestureAction?(gesture.location(in: self))
    }

    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRequireFailureOf otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        // Handle the tap only after the system long-press selection gesture fails, so selecting text does not exit the preview.
        if otherGestureRecognizer is UILongPressGestureRecognizer {
            return true
        }
        if let otherGesture = otherGestureRecognizer as? UITapGestureRecognizer,
           otherGesture.numberOfTapsRequired > 1 {
            // Give the system double-tap selection priority so the single-tap exit does not fire first.
            return true
        }
        return false
    }
}
