//
//  HapticFeedback.swift
//  MossClientUI
//

import UIKit

public func triggerImpactFeedback(style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
    let generator = UIImpactFeedbackGenerator(style: style)
    generator.prepare()
    generator.impactOccurred()
}
