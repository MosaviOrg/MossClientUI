//
//  VariantButton.swift
//  MossClientUI
//

import UIKit
import MossKit

/// A button that implements a background color and touch feedback
/// 1. Different button styles are defined via an enum
public class VariantButton: UIButton {

    private var variant: ButtonVariant

    public init(_ variant: ButtonVariant) {
        self.variant = variant
        super.init(frame: .zero)
        configureButton()
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override var isEnabled: Bool {
        didSet {
            let style = ButtonStyle.style(for: variant)
            self.backgroundColor = isEnabled ? style.backgroundColor : style.disabledBackgroundColor
        }
    }

    public override var isHighlighted: Bool {
        didSet {
            updateBackgroundColor()
        }
    }

    private func configureButton() {
        let style = ButtonStyle.style(for: variant)
        self.backgroundColor = style.backgroundColor
        self.titleLabel?.font = .pingFangSemibold(ofSize: .markLarge)

        layer.cornerRadius = 4
        clipsToBounds = true
        setTitleColor(style.textColor, for: .normal)
        setTitleColor(style.disabledTextColor, for: .disabled)
    }

    private func updateBackgroundColor() {
        let style = ButtonStyle.style(for: variant)
        if isEnabled {
            if isHighlighted {
                self.backgroundColor = style.backgroundColor.darker(by: 20)
            } else {
                self.backgroundColor = style.backgroundColor
            }
        }
    }
}

// Darken the background color while the button is pressed
extension UIColor {
    fileprivate func darker(by percentage: CGFloat) -> UIColor {
        return adjust(by: -abs(percentage))
    }

    fileprivate func adjust(by percentage: CGFloat) -> UIColor {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0

        guard getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return self }
        return UIColor(
            red: min(max(red + percentage / 100, 0), 1),
            green: min(max(green + percentage / 100, 0), 1),
            blue: min(max(blue + percentage / 100, 0), 1),
            alpha: alpha
        )
    }
}

public enum ButtonVariant {
    case primary
    case neutral
    case gray
    case text
    // More styles can be added
}

private struct ButtonStyle {
    let backgroundColor: UIColor
    let disabledBackgroundColor: UIColor
    let textColor: UIColor
    let disabledTextColor: UIColor

    static func style(for variant: ButtonVariant) -> ButtonStyle {
        switch variant {
        case .primary:
            return ButtonStyle(
                backgroundColor: UIColor.clientUI("Brand7")!,
                disabledBackgroundColor: UIColor.clientUI("Brand3")!,
                textColor: UIColor.clientUI("White_100")!,
                disabledTextColor: UIColor.clientUI("White_100")!.withAlphaComponent(0.5)
            )
        case .neutral:
            return ButtonStyle(
                backgroundColor: UIColor.clientUI("component-stroke")!,
                disabledBackgroundColor: UIColor.clientUI("component-stroke")!.withAlphaComponent(0.5),
                textColor: UIColor.clientUI("text-color-secondary")!,
                disabledTextColor: UIColor.clientUI("text-color-secondary")!.withAlphaComponent(0.5)
            )
        case .gray:
            return ButtonStyle(
                backgroundColor: UIColor.clientUI("bg-color-bottom-background")!,
                disabledBackgroundColor: UIColor.clientUI("bg-color-bottom-background")!.withAlphaComponent(0.5),
                textColor: UIColor.clientUI("text-color-placeholder")!,
                disabledTextColor: UIColor.clientUI("text-color-placeholder")!.withAlphaComponent(0.5)
            )
        case .text:
            return ButtonStyle(
                backgroundColor: .clear,
                disabledBackgroundColor: .clear,
                textColor: UIColor.clientUI("text-color-placeholder")!,
                disabledTextColor: UIColor.clientUI("text-color-placeholder")!.withAlphaComponent(0.5)
            )
        }
    }
}
