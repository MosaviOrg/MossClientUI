//
//  BaseTableViewCell.swift
//  MossClientUI
//

import UIKit

open class BaseTableViewCell: UITableViewCell {

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupSubviews()
        buildConstraints()
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    open override func updateConfiguration(using state: UICellConfigurationState) {
        backgroundConfiguration = UIBackgroundConfiguration.clear()
    }

    /// Set will enable cell setHighlighted(_,_) effect
    public var highlightedColor: UIColor?
    public var normalColor: UIColor?
    open override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        if highlighted {
            if let highlightedColor {
                contentView.backgroundColor = highlightedColor
            }
        } else {
            if let normalColor {
                contentView.backgroundColor = normalColor
            }
        }
    }

    public static var cellIdentifier: String {
        return Self.description()
    }

    open func setupSubviews() {}

    open func buildConstraints() {}

    public lazy var separatorLine: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.clientUI("component-stroke")
        return view
    }()
}
