//
//  UINavigationBar+MOSS.swift
//  MossClientUI
//

import ObjectiveC
import UIKit

/// On iOS 26 the system UINavigationBar's outer height becomes 54pt, but its inner content container is still 44pt.
/// Pages in the project and NXNavigationExtension both compute the content origin from the system navigation bar frame, so 44pt is forcibly restored here only for registered project navigation controllers.
public enum MOSSNavigationBarHeightFixer {
    private static var hasInstalled = false
    private static let navigationBarHeight: CGFloat = 44.0
    private static var extraHeightKey: UInt8 = 0
    private static var navigationControllerTypes: [UINavigationController.Type] = []

    public static func installIfNeeded(navigationControllerTypes: [UINavigationController.Type]) {
        self.navigationControllerTypes = navigationControllerTypes

        guard #available(iOS 26.0, *) else { return }
        guard hasInstalled == false else { return }
        hasInstalled = true

        swizzle(
            originalSelector: #selector(setter: UIView.frame),
            swizzledSelector: #selector(UINavigationBar.moss_setFrame(_:))
        )
        swizzle(
            originalSelector: #selector(UIView.layoutSubviews),
            swizzledSelector: #selector(UINavigationBar.moss_layoutSubviews)
        )
        swizzle(
            originalSelector: #selector(UIView.sizeThatFits(_:)),
            swizzledSelector: #selector(UINavigationBar.moss_sizeThatFits(_:))
        )
    }

    static func shouldFix(_ navigationBar: UINavigationBar) -> Bool {
        guard #available(iOS 26.0, *) else { return false }
        guard let navigationController = navigationBar.delegate as? UINavigationController else { return false }
        return navigationControllerTypes.contains { navigationController.isKind(of: $0) }
    }

    static func fixedFrame(_ frame: CGRect, for navigationBar: UINavigationBar) -> CGRect {
        guard shouldFix(navigationBar), frame.height > navigationBarHeight else {
            return frame
        }
        var fixedFrame = frame
        setExtraHeight(frame.height - navigationBarHeight, for: navigationBar)
        fixedFrame.size.height = navigationBarHeight
        return fixedFrame
    }

    static func fixedSize(_ size: CGSize, for navigationBar: UINavigationBar) -> CGSize {
        guard shouldFix(navigationBar), size.height > navigationBarHeight else {
            return size
        }
        var fixedSize = size
        fixedSize.height = navigationBarHeight
        return fixedSize
    }

    static func updateSafeAreaInsets(for navigationBar: UINavigationBar) {
        guard shouldFix(navigationBar),
              let navigationController = navigationBar.delegate as? UINavigationController else {
            return
        }
        let extraHeight = extraHeight(for: navigationBar)
        navigationController.viewControllers.forEach { viewController in
            var insets = viewController.additionalSafeAreaInsets
            let targetTop = -extraHeight
            guard insets.top != targetTop else { return }
            insets.top = targetTop
            viewController.additionalSafeAreaInsets = insets
        }
    }

    private static func swizzle(originalSelector: Selector, swizzledSelector: Selector) {
        let cls: AnyClass = UINavigationBar.self
        guard let originalMethod = class_getInstanceMethod(cls, originalSelector),
              let swizzledMethod = class_getInstanceMethod(cls, swizzledSelector) else {
            return
        }

        let didAddMethod = class_addMethod(
            cls,
            originalSelector,
            method_getImplementation(swizzledMethod),
            method_getTypeEncoding(swizzledMethod)
        )

        if didAddMethod {
            class_replaceMethod(
                cls,
                swizzledSelector,
                method_getImplementation(originalMethod),
                method_getTypeEncoding(originalMethod)
            )
        } else {
            method_exchangeImplementations(originalMethod, swizzledMethod)
        }
    }

    private static func extraHeight(for navigationBar: UINavigationBar) -> CGFloat {
        guard let number = objc_getAssociatedObject(navigationBar, &extraHeightKey) as? NSNumber else {
            return 0.0
        }
        return CGFloat(number.doubleValue)
    }

    private static func setExtraHeight(_ extraHeight: CGFloat, for navigationBar: UINavigationBar) {
        objc_setAssociatedObject(
            navigationBar,
            &extraHeightKey,
            NSNumber(value: max(0.0, extraHeight)),
            .OBJC_ASSOCIATION_RETAIN_NONATOMIC
        )
    }
}

private extension UINavigationBar {
    @objc func moss_setFrame(_ frame: CGRect) {
        moss_setFrame(MOSSNavigationBarHeightFixer.fixedFrame(frame, for: self))
    }

    @objc func moss_layoutSubviews() {
        if MOSSNavigationBarHeightFixer.shouldFix(self) {
            frame = MOSSNavigationBarHeightFixer.fixedFrame(frame, for: self)
            MOSSNavigationBarHeightFixer.updateSafeAreaInsets(for: self)
        }
        moss_layoutSubviews()
    }

    @objc func moss_sizeThatFits(_ size: CGSize) -> CGSize {
        let result = moss_sizeThatFits(size)
        return MOSSNavigationBarHeightFixer.fixedSize(result, for: self)
    }
}
