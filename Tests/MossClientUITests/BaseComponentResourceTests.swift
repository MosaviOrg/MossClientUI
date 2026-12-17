//
//  BaseComponentResourceTests.swift
//  MossClientUITests
//

import UIKit
import XCTest
import MossClientUI

private final class HostTableCell: BaseTableViewCell {
    private(set) var setupSteps: [String] = []

    override func setupSubviews() {
        setupSteps.append("subviews")
    }

    override func buildConstraints() {
        setupSteps.append("constraints")
    }
}

private final class HostNavigationController: BaseNavigationController {
    override func viewDidLoad() {
        super.viewDidLoad()
    }
}

final class BaseComponentResourceTests: XCTestCase {
    @MainActor
    func testExternalTableCellPreservesSetupAndHighlightBehavior() {
        let cell = HostTableCell(style: .default, reuseIdentifier: "cell")

        XCTAssertEqual(cell.setupSteps, ["subviews", "constraints"])
        XCTAssertEqual(HostTableCell.cellIdentifier, HostTableCell.description())

        cell.normalColor = .blue
        cell.highlightedColor = .red
        cell.setHighlighted(true, animated: false)
        XCTAssertEqual(cell.contentView.backgroundColor, .red)

        cell.setHighlighted(false, animated: false)
        XCTAssertEqual(cell.contentView.backgroundColor, .blue)

        cell.highlightedColor = nil
        cell.setHighlighted(true, animated: false)
        XCTAssertEqual(cell.contentView.backgroundColor, .blue)
    }

    @MainActor
    func testBaseComponentsLoadTheirOwnLightAndDarkResources() throws {
        let cell = HostTableCell(style: .default, reuseIdentifier: "cell")
        let navigation = HostNavigationController(rootViewController: UIViewController())
        let controller = BaseViewController()
        navigation.loadViewIfNeeded()

        XCTAssertEqual(navigation.modalPresentationStyle, .fullScreen)
        XCTAssertEqual(controller.nx_backImageInsets, UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 0))

        let separatorColor = try XCTUnwrap(cell.separatorLine.backgroundColor)
        let backgroundColor = try XCTUnwrap(navigation.view.backgroundColor)
        let titleColor = try XCTUnwrap(controller.nx_titleTextAttributes?[.foregroundColor] as? UIColor)
        let image = try XCTUnwrap(controller.nx_backImage)
        let imageAsset = try XCTUnwrap(image.imageAsset)

        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            let isDark = style == .dark
            assertColor(separatorColor, traits: traits, component: isDark ? 0x2C : 0xDC)
            assertColor(backgroundColor, traits: traits, component: isDark ? 0x24 : 0xFF)
            assertColor(titleColor, traits: traits, component: isDark ? 0xFF : 0x00)
            XCTAssertEqual(imageAsset.image(with: traits).size, CGSize(width: 24, height: 24))
        }
    }

    private func assertColor(
        _ color: UIColor,
        traits: UITraitCollection,
        component: CGFloat,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        XCTAssertTrue(color.resolvedColor(with: traits).getRed(&red, green: &green, blue: &blue, alpha: &alpha), file: file, line: line)
        XCTAssertEqual(red, component / 255, accuracy: 0.001, file: file, line: line)
        XCTAssertEqual(green, component / 255, accuracy: 0.001, file: file, line: line)
        XCTAssertEqual(blue, component / 255, accuracy: 0.001, file: file, line: line)
        XCTAssertEqual(alpha, 1, accuracy: 0.001, file: file, line: line)
    }
}
