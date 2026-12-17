//
//  BulletLabel.swift
//  MossClientUI
//

import UIKit
import MossKit

public class BulletLabel: UILabel {
    public override init(frame: CGRect) {
        super.init(frame: frame)
        numberOfLines = 0
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func setBulletText(_ text: String) {
        attributedText = makeBulletAttributedText(makeBulletLines(text))
    }

    public func setAttributedText(
        _ text: String,
        font: UIFont = .pingFangRegular(ofSize: .bodyMedium),
        textColor: UIColor? = nil,
        lineHeight: CGFloat? = nil,
        paragraphSpacing: CGFloat = 8
    ) {
        let lines = makeBulletLines(text)
        attributedText = makeBulletAttributedText(
            lines,
            font: font,
            textColor: textColor ?? UIColor.clientUI("text-color-primary")!,
            lineHeight: lineHeight,
            paragraphSpacing: paragraphSpacing
        )
    }

    func makeBulletAttributedText(_ lines: [String]) -> NSAttributedString {
        return makeBulletAttributedText(
            lines,
            font: .pingFangRegular(ofSize: .bodyMedium),
            textColor: UIColor.clientUI("text-color-primary")!,
            paragraphSpacing: 8
        )
    }

    private func makeBulletLines(_ text: String) -> [String] {
        return text
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { line -> String in
                if line.hasPrefix("•") {
                    return line.dropFirst().trimmingCharacters(in: .whitespaces)
                }
                return line
            }
    }

    private func makeBulletAttributedText(
        _ lines: [String],
        font: UIFont,
        textColor: UIColor,
        lineHeight: CGFloat? = nil,
        paragraphSpacing: CGFloat
    ) -> NSAttributedString {
        let result = NSMutableAttributedString()

        lines.enumerated().forEach { index, line in
            let paragraph = NSMutableParagraphStyle()
            paragraph.paragraphSpacing = index == lines.count - 1 ? 0 : paragraphSpacing
            paragraph.firstLineHeadIndent = 0
            paragraph.headIndent = 24
            paragraph.tailIndent = -6
            if let lineHeight {
                paragraph.minimumLineHeight = lineHeight
                paragraph.maximumLineHeight = lineHeight
            }

            let tab = NSTextTab(textAlignment: .left, location: 12)
            paragraph.tabStops = [tab]
            paragraph.defaultTabInterval = 12

            let text = "\t•\t\(line)\n"
            let attr = NSAttributedString(
                string: text,
                attributes: [
                    .font: font,
                    .foregroundColor: textColor,
                    .paragraphStyle: paragraph
                ]
            )
            result.append(attr)
        }

        if result.string.hasSuffix("\n") {
            result.deleteCharacters(in: NSRange(location: result.length - 1, length: 1))
        }
        return result
    }
}
