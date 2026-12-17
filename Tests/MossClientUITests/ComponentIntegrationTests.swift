//
//  ComponentIntegrationTests.swift
//  MossClientUITests
//

import UIKit
import XCTest
import MossClientUI

private final class HostView: BaseView {
    private(set) var setupSteps: [String] = []

    override func setupSubviews() {
        setupSteps.append("subviews")
    }

    override func buildConstraints() {
        setupSteps.append("constraints")
    }
}

private final class HostCollectionCell: BaseCollectionViewCell {
    private(set) var setupSteps: [String] = []

    override func setupSubviews() {
        setupSteps.append("subviews")
    }

    override func buildConstraints() {
        setupSteps.append("constraints")
    }
}

private final class HostHeaderView: BaseTableViewHeaderFooterView {
    private(set) var setupSteps: [String] = []

    override func setupSubviews() {
        setupSteps.append("subviews")
    }

    override func buildConstraints() {
        setupSteps.append("constraints")
    }
}

private final class HostPresentationController: TopOffsetPresentationController {
    override var topOffset: CGFloat {
        return 210
    }
}

private final class HostViewController: BaseViewController {
    private(set) var keyboardEventCount = 0

    override func setupSubviews() {}

    override func buildConstaints() {}

    override func keyboardWillShow(notification: Notification) {
        keyboardEventCount += 1
    }
}

final class ComponentIntegrationTests: XCTestCase {
    @MainActor
    func testExternalViewControllerUsesNavigationLayoutAndKeyboardHooks() {
        let controller = HostViewController()
        let itemView = controller.makeLeftNavigationItemView([UIView(), UIView()], spacing: 12)

        XCTAssertEqual(itemView.arrangedSubviews.count, 2)
        XCTAssertEqual(itemView.axis, .horizontal)
        XCTAssertEqual(itemView.alignment, .center)
        XCTAssertEqual(itemView.spacing, 12)

        controller.addKeyboardObserver()
        NotificationCenter.default.post(name: UIResponder.keyboardWillShowNotification, object: nil)

        XCTAssertEqual(controller.keyboardEventCount, 1)

        controller.removeKeyboardObserver()
        NotificationCenter.default.post(name: UIResponder.keyboardWillShowNotification, object: nil)

        XCTAssertEqual(controller.keyboardEventCount, 1)
    }

    @MainActor
    func testExternalSubclassesReceiveSetupCallbacksInOriginalOrder() {
        let view = HostView(frame: .zero)
        let cell = HostCollectionCell(frame: .zero)
        let header = HostHeaderView(reuseIdentifier: "header")

        XCTAssertEqual(view.setupSteps, ["subviews", "constraints"])
        XCTAssertEqual(cell.setupSteps, ["subviews", "constraints"])
        XCTAssertEqual(header.setupSteps, ["subviews", "constraints"])
    }

    @MainActor
    func testTriangleCanUseTheExistingHostConfiguration() {
        let config = RoundedTriangleConfig(
            radius: 8,
            backgroundColor: .red,
            cornerRadius: 2
        )
        let view = RoundedTriangleView(config: config)

        XCTAssertEqual(view.config.radius, 8)
        XCTAssertEqual(view.config.backgroundColor, .red)
        XCTAssertEqual(view.config.cornerRadius, 2)
        XCTAssertFalse(view.config.useStroke)
        XCTAssertNil(view.config.strokeWidth)
        XCTAssertNil(view.config.strokeColor)
    }

    @MainActor
    func testHostCanOverridePresentationOffsetAndConfigureDimmingTap() {
        let controller = HostPresentationController(
            presentedViewController: UIViewController(),
            presenting: nil
        )

        XCTAssertEqual(controller.topOffset, 210)
        XCTAssertTrue(controller.allowsDismissOnDimmingViewTap)

        controller.allowsDismissOnDimmingViewTap = false

        XCTAssertFalse(controller.allowsDismissOnDimmingViewTap)
    }
}
