//
//  RoundedTriangleView.swift
//  MossClientUI
//

import UIKit

public struct RoundedTriangleConfig {
    /// Radius of the triangle's circumscribed circle
    public var radius: CGFloat
    public var backgroundColor: UIColor
    public var useStroke: Bool
    public var strokeWidth: CGFloat?
    public var strokeColor: UIColor?
    public var cornerRadius: CGFloat?

    public init(
        radius: CGFloat = 16,
        backgroundColor: UIColor = .green,
        useStroke: Bool = false,
        strokeWidth: CGFloat? = nil,
        strokeColor: UIColor? = nil,
        cornerRadius: CGFloat? = nil
    ) {
        self.radius = radius
        self.backgroundColor = backgroundColor
        self.useStroke = useStroke
        self.strokeWidth = strokeWidth
        self.strokeColor = strokeColor
        self.cornerRadius = cornerRadius
    }
}

open class RoundedTriangleView: UIView {
    public var config: RoundedTriangleConfig {
        didSet {
            setNeedsDisplay()
        }
    }

    public override init(frame: CGRect) {
        self.config = RoundedTriangleConfig()
        super.init(frame: frame)
        backgroundColor = .clear
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public convenience init(config: RoundedTriangleConfig) {
        self.init(frame: .zero)
        self.config = config
    }

    open override func draw(_ rect: CGRect) {
        guard UIGraphicsGetCurrentContext() != nil else { return }

        let radius = config.radius
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let cornerRadius = config.cornerRadius ?? 0
        let angle = CGFloat.pi * 2 / 3
        let startAngle = -CGFloat.pi / 2

        var points: [CGPoint] = []
        for i in 0..<3 {
            let theta = startAngle + angle * CGFloat(i)
            let x = center.x + radius * cos(theta)
            let y = center.y + radius * sin(theta)
            points.append(CGPoint(x: x, y: y))
        }

        // Draw a rounded triangle with UIBezierPath
        let path = UIBezierPath()
        for i in 0..<3 {
            let prev = points[(i + 2) % 3]
            let curr = points[i]
            let next = points[(i + 1) % 3]

            // Compute the tangent direction at each corner
            let prevDir = CGPoint(x: curr.x - prev.x, y: curr.y - prev.y)
            let nextDir = CGPoint(x: next.x - curr.x, y: next.y - curr.y)
            let prevLen = sqrt(prevDir.x * prevDir.x + prevDir.y * prevDir.y)
            let nextLen = sqrt(nextDir.x * nextDir.x + nextDir.y * nextDir.y)

            // Compute the start and end points of each rounded corner
            let prevOffset = CGPoint(x: curr.x - prevDir.x / prevLen * cornerRadius, y: curr.y - prevDir.y / prevLen * cornerRadius)
            let nextOffset = CGPoint(x: curr.x + nextDir.x / nextLen * cornerRadius, y: curr.y + nextDir.y / nextLen * cornerRadius)

            if i == 0 {
                path.move(to: prevOffset)
            } else {
                path.addLine(to: prevOffset)
            }
            path.addQuadCurve(to: nextOffset, controlPoint: curr)
        }
        path.close()

        // Fill the background color
        config.backgroundColor.setFill()
        path.fill()

        // Optional: stroke
        if config.useStroke {
            (config.strokeColor ?? UIColor.systemBlue).setStroke()
            path.lineWidth = config.strokeWidth ?? 1
            path.stroke()
        }
    }
}
