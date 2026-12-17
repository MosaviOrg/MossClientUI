//
//  DirectionalGradientView.swift
//  MossClientUI
//

import UIKit

open class DirectionalGradientView: UIView {

    public enum Direction {
        case top
        case bottom
        case left
        case right
    }

    public var direction: Direction = .top {
        didSet {
            updateGradientPoints()
        }
    }

    public var baseColor: UIColor = .black {
        didSet {
            updateGradientColors()
        }
    }

    private let gradientLayer = CAGradientLayer()

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        updateGradientPoints()
        gradientLayer.frame = bounds

        layer.insertSublayer(gradientLayer, at: 0)
    }

    open override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }

    private func updateGradientPoints() {
        switch direction {
        case .top:
            gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
            gradientLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
        case .bottom:
            gradientLayer.startPoint = CGPoint(x: 0.5, y: 1.0)
            gradientLayer.endPoint = CGPoint(x: 0.5, y: 0.0)
        case .left:
            gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.5)
            gradientLayer.endPoint = CGPoint(x: 1.0, y: 0.5)
        case .right:
            gradientLayer.startPoint = CGPoint(x: 1.0, y: 0.5)
            gradientLayer.endPoint = CGPoint(x: 0.0, y: 0.5)
        }
    }

    private func updateGradientColors() {
        gradientLayer.colors = [
            baseColor.cgColor,
            baseColor.withAlphaComponent(0).cgColor
        ]
    }
}
