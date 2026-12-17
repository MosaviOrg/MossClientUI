//
//  CircularProgressView.swift
//  MossClientUI
//

import UIKit
import MossKit

open class CircularProgressView: UIView {

    private var progressLayer = CAShapeLayer()
    private var trackLayer = CAShapeLayer()
    private var progressLabel = UILabel()
    private var lastCircularProgress = 0.0

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
        createCircularPath()
        setupLabel()
    }

    private func createCircularPath() {
        let width = self.width
        let center = CGPoint(x: frame.size.width / 2.0, y: frame.size.height / 2.0)
        let circularPath = UIBezierPath(arcCenter: center,
                                        radius: width / 2.0,
                                        startAngle: -.pi / 2,
                                        endAngle: 1.5 * .pi,
                                        clockwise: true)

        trackLayer.path = circularPath.cgPath
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.strokeColor = UIColor.clientUI("White_35")!.cgColor
        trackLayer.lineWidth = 6.0
        trackLayer.lineCap = .round
        layer.addSublayer(trackLayer)

        progressLayer.path = circularPath.cgPath
        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.strokeColor = UIColor.clientUI("White_100")!.cgColor
        progressLayer.lineWidth = 6.0
        progressLayer.lineCap = .round
        progressLayer.strokeEnd = 0
        layer.addSublayer(progressLayer)
    }

    private func setupLabel() {
        progressLabel = UILabel()
        progressLabel.frame = CGRect(x: 0, y: 0, width: width, height: height)
        progressLabel.center = CGPoint(x: frame.size.width / 2, y: frame.size.height / 2)
        progressLabel.textAlignment = .center
        progressLabel.font = .pingFangSemibold(ofSize: .headlineSmall)
        progressLabel.textColor = UIColor.clientUI("White_100")
        progressLabel.text = "0%"
        addSubview(progressLabel)
    }

    public func setProgress(to progressConstant: Float) {
        let circularProgress = CGFloat(progressConstant) / 100

        progressLayer.strokeEnd = circularProgress
        progressLabel.text = "\(Int(progressConstant))%"
    }

    public func animateProgress(to progressConstant: Float) {
        let circularProgress = CGFloat(progressConstant) / 100

        let animation = CABasicAnimation(keyPath: "strokeEnd")
        animation.fromValue = lastCircularProgress
        animation.toValue = circularProgress
        animation.duration = 0.25
        animation.fillMode = .forwards
        animation.isRemovedOnCompletion = false
        progressLayer.add(animation, forKey: "progressAnim")

        lastCircularProgress = circularProgress
        progressLabel.text = "\(Int(progressConstant))%"
    }
}
