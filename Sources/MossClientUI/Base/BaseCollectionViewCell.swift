//
//  BaseCollectionViewCell.swift
//  MossClientUI
//

import UIKit

open class BaseCollectionViewCell: UICollectionViewCell {
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
        buildConstraints()
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    open override func updateConfiguration(using state: UICellConfigurationState) {
        backgroundConfiguration = UIBackgroundConfiguration.clear()
    }

    public static var cellIdentifier: String {
        return Self.description()
    }

    open func setupSubviews() {}

    open func buildConstraints() {}
}
