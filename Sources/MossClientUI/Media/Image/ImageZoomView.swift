//
//  ImageZoomView.swift
//  MossClientUI
//

import MossKit
import UIKit

class ImageZoomView: UIView {

    fileprivate var maxScale: CGFloat = 3.0
    fileprivate let minScale: CGFloat = 1.0

    fileprivate var newImage: UIImageView!  // New image
    fileprivate var oldImage: UIImageView!  // Original image

    fileprivate let animDuration: TimeInterval = 0.3 // Animation duration
    fileprivate var scale: CGFloat = 1.0    // Current zoom scale
    fileprivate var touchX: CGFloat = 0.0   // X coordinate of the double-tap point
    fileprivate var touchY: CGFloat = 0.0   // Y coordinate of the double-tap point
    fileprivate var isHideAnimate = false   // Whether to hide the animation

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.addSubview(scrollView)

        let oneTapGesture = UITapGestureRecognizer(target: self, action: #selector(tapGestureAction(sender:)))
        oneTapGesture.numberOfTapsRequired = 1
        self.addGestureRecognizer(oneTapGesture)

        let twoTapGesture = UITapGestureRecognizer(target: self, action: #selector(tapGestureAction(sender:)))
        twoTapGesture.numberOfTapsRequired = 2
        self.scrollView.addGestureRecognizer(twoTapGesture)
        oneTapGesture.require(toFail: twoTapGesture)

        let longPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPressGesture(_:)))
        self.addGestureRecognizer(longPressGesture)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public var enableLongPress: Bool = false

    public func updateImageView(imageView: UIImageView) {
        oldImage = imageView

        newImage?.removeFromSuperview()
        newImage = UIImageView(image: imageView.image)
        newImage.contentMode = .scaleAspectFill
        newImage.frame = .init(origin: oldPoint, size: imageView.bounds.size)
        scrollView.addSubview(newImage)
        scrollViewDidZoom(scrollView)
    }

    // Original position
    fileprivate lazy var oldPoint: CGPoint = {
        let superview = oldImage?.superview
        let view = viewController()?.view
        let frame = superview?.convert(oldImage.frame, to: view)
        return frame?.origin ?? oldImage.origin
    }()

    /// Scroll view
    fileprivate lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView(frame: bounds)
        scrollView.minimumZoomScale = minScale
        scrollView.maximumZoomScale = maxScale
        scrollView.delegate = self
        scrollView.backgroundColor = .black
        scrollView.alwaysBounceVertical = true
        scrollView.alwaysBounceHorizontal = true
        scrollView.contentInsetAdjustmentBehavior = .never
        return scrollView
    }()

    // Tap gesture event
    @objc private func tapGestureAction(sender: UITapGestureRecognizer) {
        if sender.numberOfTapsRequired > 1 {
            self.touchX = sender.location(in: sender.view).x
            self.touchY = sender.location(in: sender.view).y
            if scale > 1.0 {
                scale = 1.0
                scrollView.setZoomScale(scale, animated: true)
            } else {
                scale = maxScale
                scrollView.setZoomScale(maxScale, animated: true)
            }
        }
    }

    private var sheetVC: PhotoSelectSheetViewController?
    @objc private func handleLongPressGesture(_ gesture: UILongPressGestureRecognizer) {
        guard enableLongPress else { return }
        if gesture.state == .began {
            var config = PhotoSelectSheetViewController.Configuration.default()
            config.enableSave = true
            config.savedImage = newImage.image
            let sheetVC = PhotoSelectSheetViewController(config: config)
            self.sheetVC = sheetVC
            viewController()?.present(sheetVC, animated: true)
        }
    }
}

extension ImageZoomView: UIScrollViewDelegate {
    /// Sets the subview of the scrollView to zoom
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return newImage
    }

    /// Called when the scrollView zooms
    /// - Computes the position that keeps newImage centered while zooming
    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        if frame.height > newImage.frame.height {
            newImage.frame.origin.y = (frame.height - newImage.frame.height) / 2
        } else {
            newImage.frame.origin.y = 0
        }
    }

    /// Saves the current zoom scale
    func scrollViewDidEndZooming(_ scrollView: UIScrollView, with view: UIView?, atScale scale: CGFloat) {
        self.scale = scale
    }
}
