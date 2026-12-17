//
//  CommonComponentMigrationTests.swift
//  MossClientUITests
//

import UIKit
import XCTest
import MossNostrKit
@testable import MossClientUI

final class CommonComponentMigrationTests: XCTestCase {
    @MainActor
    func testPrivateKeyDisplayHandlesEmptyKeyAndPreservesMasking() throws {
        let view = KeyPairCopyView(keyPair: nil, viewType: .private)
        XCTAssertEqual(view.keyLabel.text, "")

        let keyPair = try XCTUnwrap(KeyPair(privateKeyHex: String(repeating: "0", count: 63) + "1"))
        view.keyPair = keyPair
        let maskedText = Nostr.privateKeyPrefix + String(repeating: "*", count: keyPair.nsec.count - Nostr.privateKeyPrefix.count)
        XCTAssertEqual(view.keyLabel.text, maskedText)

        view.keyPair = nil
        XCTAssertEqual(view.keyLabel.text, "")

        view.keyPair = keyPair
        view.eyeButton.simulateActions(for: .touchUpInside)
        XCTAssertEqual(view.keyLabel.text, keyPair.nsec)

        view.keyPair = nil
        XCTAssertEqual(view.keyLabel.text, "")
        view.eyeButton.simulateActions(for: .touchUpInside)
        XCTAssertEqual(view.keyLabel.text, "")

        view.keyPair = keyPair
        XCTAssertEqual(view.keyLabel.text, maskedText)
    }

    @MainActor
    func testYearSelectionKeepsInitializationAndProgrammaticClampingSeparate() {
        let currentYear = Calendar.current.component(.year, from: Date())
        let picker = YearPicker(defaultYear: 2024, maxYear: currentYear + 2)
        var changedYear: Int?
        picker.onYearChanged = { changedYear = $0 }

        XCTAssertEqual(picker.minYear, 2025)
        XCTAssertEqual(picker.selectedYear, 2025)
        XCTAssertEqual(picker.pickerView(picker, numberOfRowsInComponent: 0), currentYear + 2 - 2025 + 1)

        let lastRow = picker.pickerView(picker, numberOfRowsInComponent: 0) - 1
        picker.pickerView(picker, didSelectRow: lastRow, inComponent: 0)
        XCTAssertEqual(picker.selectedYear, currentYear + 2)
        XCTAssertEqual(changedYear, currentYear + 2)

        picker.setYear(currentYear + 2, animated: false)
        XCTAssertEqual(picker.selectedYear, currentYear)
        XCTAssertEqual(changedYear, currentYear + 2)
    }

    @MainActor
    func testBackgroundTouchPassesThroughWithoutInterceptingSubviews() {
        let view = TouchPassthroughView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        let child = UIView(frame: CGRect(x: 10, y: 10, width: 20, height: 20))
        view.addSubview(child)
        var touchCount = 0
        view.touchBlock = { touchCount += 1 }

        XCTAssertNil(view.hitTest(CGPoint(x: 80, y: 80), with: nil))
        XCTAssertEqual(touchCount, 1)
        XCTAssertTrue(view.hitTest(CGPoint(x: 15, y: 15), with: nil) === child)
        XCTAssertEqual(touchCount, 1)

        view.allowsTouchPassthrough = false
        XCTAssertTrue(view.hitTest(CGPoint(x: 80, y: 80), with: nil) === view)
        XCTAssertEqual(touchCount, 1)
    }

    @MainActor
    func testSingleTapWaitsForTextSelectionGestures() throws {
        let view = TapGestureTextView()
        let taps = view.gestureRecognizers?.compactMap { $0 as? UITapGestureRecognizer }
        let tap = try XCTUnwrap(taps?.first { $0.delegate === view && !$0.cancelsTouchesInView })
        XCTAssertEqual(tap.numberOfTapsRequired, 1)

        let longPress = UILongPressGestureRecognizer()
        let doubleTap = UITapGestureRecognizer()
        doubleTap.numberOfTapsRequired = 2

        XCTAssertTrue(view.gestureRecognizer(tap, shouldRequireFailureOf: longPress))
        XCTAssertTrue(view.gestureRecognizer(tap, shouldRequireFailureOf: doubleTap))
        XCTAssertFalse(view.gestureRecognizer(tap, shouldRequireFailureOf: UIPanGestureRecognizer()))
    }

    @MainActor
    func testCircularProgressPreservesPercentageAndAnimationState() throws {
        let view = CircularProgressView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        let layers = try XCTUnwrap(view.layer.sublayers?.compactMap { $0 as? CAShapeLayer })
        XCTAssertEqual(layers.count, 2)
        let trackLayer = layers[0]
        let progressLayer = layers[1]
        let label = try XCTUnwrap(view.subviews.compactMap { $0 as? UILabel }.first)
        let trackColor = try XCTUnwrap(trackLayer.strokeColor)
        let progressColor = try XCTUnwrap(progressLayer.strokeColor)

        XCTAssertEqual(trackLayer.lineWidth, 6)
        XCTAssertEqual(trackColor.alpha, 0.35, accuracy: 0.001)
        XCTAssertEqual(progressColor.components?.first ?? 0, 254.0 / 255, accuracy: 0.001)
        XCTAssertEqual(label.text, "0%")

        view.setProgress(to: 37.9)
        XCTAssertEqual(progressLayer.strokeEnd, CGFloat(Float(37.9)) / 100, accuracy: 0.0001)
        XCTAssertEqual(label.text, "37%")

        view.animateProgress(to: 60)
        let firstAnimation = try XCTUnwrap(progressLayer.animation(forKey: "progressAnim") as? CABasicAnimation)
        XCTAssertEqual((firstAnimation.fromValue as? NSNumber)?.doubleValue, 0)
        XCTAssertEqual(firstAnimation.duration, 0.25)
        XCTAssertFalse(firstAnimation.isRemovedOnCompletion)

        view.animateProgress(to: 80)
        let nextAnimation = try XCTUnwrap(progressLayer.animation(forKey: "progressAnim") as? CABasicAnimation)
        XCTAssertEqual((nextAnimation.fromValue as? NSNumber)?.doubleValue, 0.6)
        XCTAssertEqual((nextAnimation.toValue as? NSNumber)?.doubleValue, 0.8)
        XCTAssertEqual(label.text, "80%")
    }
}
