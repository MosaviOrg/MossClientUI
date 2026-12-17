//
//  MSAlert.swift
//  MossClientUI
//

import UIKit
import MossClientCore
import Foundation
import SwiftUI
import AlertToast
import SnapKit
import MossKit

public struct MSAlertConfiguration {
    public static var loadingConfig: Self {
        return .default()
            .setAlertType(.loading)
            .setDuration(0)
            .setTapToDismiss(false)
            .setPresentsOnWindow(true)
    }

    public weak var fromViewController: UIViewController?
    /// Explicitly specified host window; held weakly so the toast's dismissal timer does not extend the call window's lifetime.
    weak var hostWindow: UIWindow?
    public var alertType: AlertToast.AlertType = .regular
    public var title: String = ""
    public var subTitle: String?
    public var duration: TimeInterval = 2.0
    public var tapToDismiss: Bool = false
    var presentsOnWindow: Bool = false

    public static func `default`() -> Self {
        var configuration = MSAlertConfiguration()
        configuration.fromViewController = Responder.topViewController
        return configuration
    }

    public func setFrom(_ fromViewController: UIViewController) -> Self {
        var newConfig = self
        newConfig.fromViewController = fromViewController
        return newConfig
    }

    /// Specifies the window that directly hosts the toast, taking priority over the source page and automatic window resolution.
    /// - Parameter hostWindow: The presentation window whose lifetime is managed by the caller; intended for toasts inside a standalone window.
    /// - Returns: A new configuration holding a weak reference to the host; other configurations without a specified window keep the existing resolution rules.
    public func setHostWindow(_ hostWindow: UIWindow) -> Self {
        var newConfig = self
        // Store only the explicit host without rewriting the page or loading configuration, to avoid affecting other presentation entry points.
        newConfig.hostWindow = hostWindow
        return newConfig
    }

    public func setAlertType(_ alertType: AlertToast.AlertType) -> Self {
        var newConfig = self
        newConfig.alertType = alertType
        return newConfig
    }

    public func setTitle(_ title: String) -> Self {
        var newConfig = self
        newConfig.title = title
        return newConfig
    }

    public func setSubTitle(_ subTitle: String?) -> Self {
        var newConfig = self
        newConfig.subTitle = subTitle
        return newConfig
    }

    public func setDuration(_ duration: TimeInterval) -> Self {
        var newConfig = self
        newConfig.duration = duration
        return newConfig
    }

    public func setTapToDismiss(_ tapToDismiss: Bool) -> Self {
        var newConfig = self
        newConfig.tapToDismiss = tapToDismiss
        return newConfig
    }

    func setPresentsOnWindow(_ presentsOnWindow: Bool) -> Self {
        var newConfig = self
        newConfig.presentsOnWindow = presentsOnWindow
        return newConfig
    }
}

/// Alert component
public class MSAlert: NSObject {
    deinit {
        MSLogger.info("MSAlert deinit")
    }

    // MARK: Init
    public static func `default`(configuration: MSAlertConfiguration? = nil) -> Self {
        if let configuration {
            let manager = Self.init(with: configuration)
            return manager
        }
        return Self.init(with: MSAlertConfiguration.default())
    }

    private let configuration: MSAlertConfiguration
    public required init(with configuration: MSAlertConfiguration) {
        self.configuration = configuration
    }

    // MARK: Public
    public func presentAlert() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async {
                self.presentAlert()
            }
            return
        }
        Self.cancelPreviousPerformRequests(withTarget: self)
        guard let hostView = resolveHostView() else { return }
        alertView.removeFromSuperview()
        hostView.addSubview(alertView)
        alertView.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
        }

        if configuration.duration > 0 {
            self.perform(#selector(dismissAlert), with: nil, afterDelay: configuration.duration)
        }
    }

    @objc public func dismissAlert() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async {
                self.dismissAlert()
            }
            return
        }
        alertView.removeFromSuperview()
    }

    // MARK: Private
    @objc private func tapToDismissAction() {
        guard configuration.tapToDismiss else { return }
        dismissAlert()
    }

    private lazy var alertView: MSAlertView = {
        let view = MSAlertView(with: configuration)
        view.touchBlock = { [weak self] in
            guard let self else { return }
            tapToDismissAction()
        }
        return view
    }()

    /// Resolves the host for this presentation in priority order: explicit window, automatic window, source page.
    /// - Returns: The view the toast container fills; nil when no host is available.
    private func resolveHostView() -> UIView? {
        // The standalone call window sits above the app's main window; attaching directly to the window also keeps it from being hidden with full-screen pages.
        if let hostWindow = configuration.hostWindow {
            return hostWindow
        }

        // Regular toasts and loading without a specified host keep their existing page/window resolution paths.
        if configuration.presentsOnWindow {
            return resolveHostWindow()
        }

        guard let fromViewController = configuration.fromViewController else { return nil }
        return resolveHostViewController(from: fromViewController).view
    }

    /// Loading is preferably attached to the source page's window so it never crosses windows with multiple scenes.
    /// If the source page is not yet in the hierarchy, falls back to the key window of the current foreground scene.
    private func resolveHostWindow() -> UIWindow? {
        if let window = configuration.fromViewController?.viewIfLoaded?.window {
            return window
        }

        let foregroundWindows = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .filter { $0.activationState == .foregroundActive }
            .flatMap(\.windows)

        if let keyWindow = foregroundWindows.first(where: { $0.isKeyWindow }) {
            return keyWindow
        }

        return foregroundWindows.first {
            !$0.isHidden && $0.alpha > 0 && $0.windowLevel == .normal
        }
    }

    /// Resolves the actual host to attach to:
    /// - If a container controller is explicitly passed in, the container itself is kept as the host
    /// - If a presented page exists, recurse to the topmost presented page
    private func resolveHostViewController(from viewController: UIViewController) -> UIViewController {
        if let navigationController = viewController as? UINavigationController {
            // When a navigation controller is passed in, do not descend into child pages so the toast stays visible after page transitions.
            return navigationController
        }
        if let tabBarController = viewController as? UITabBarController {
            return tabBarController
        }
        if let splitViewController = viewController as? UISplitViewController {
            return splitViewController
        }
        if let presentedViewController = viewController.presentedViewController {
            return resolveHostViewController(from: presentedViewController)
        }
        return viewController
    }

}

final class MSAlertView: TouchPassthroughView {
    private let configuration: MSAlertConfiguration

    init(with configuration: MSAlertConfiguration) {
        self.configuration = configuration
        super.init(frame: .zero)
        backgroundColor = .clear
        allowsTouchPassthrough = configuration.tapToDismiss
        setupAlert()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupAlert() {
        addSubview(hostingController.view)
        hostingController.view.snp.makeConstraints { make in
            make.width.equalToSuperview().multipliedBy(0.6)
            make.center.equalToSuperview()
        }
    }

    private lazy var hostingController: UIViewController = {
        let hc = UIHostingController(rootView: alert)
        hc.view.backgroundColor = .clear
        return hc
    }()

    @ViewBuilder
    private var alert: some View {
        let titleFont = Font(UIFont.pingFangRegular(ofSize: .titleMedium))
        let subTitleFont = Font(UIFont.pingFangRegular(ofSize: .titleSmall))
        switch configuration.alertType {
        case let .image(name, color):
            // Keeps the layout of AlertToast's image branch but uses the SDK bundle; see THIRD_PARTY_NOTICES.md for the source.
            VStack {
                Spacer()
                Image(name, bundle: .module)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .scaledToFit()
                    .frame(maxWidth: 50, maxHeight: 50, alignment: .center)
                    .foregroundColor(color)
                    .padding(.bottom)
                Spacer()
                VStack(spacing: 2) {
                    Text(LocalizedStringKey(configuration.title), bundle: .module)
                        .font(subTitleFont)
                        .multilineTextAlignment(.center)
                        .foregroundColor(Color("White_100", bundle: .module))
                }
            }
            .padding()
            .frame(maxWidth: 175, maxHeight: 256, alignment: .center)
            .background(Color("Black_70", bundle: .module))
            .cornerRadius(10)
        default:
            let style = AlertToast.AlertStyle.style(
                backgroundColor: Color("Black_70", bundle: .module),
                titleColor: Color("White_100", bundle: .module),
                subTitleColor: Color("White_100", bundle: .module),
                titleFont: titleFont,
                subTitleFont: subTitleFont
            )
            AlertToast(
                displayMode: .alert,
                type: configuration.alertType,
                title: configuration.title,
                subTitle: configuration.subTitle,
                style: style
            )
        }
    }
}
