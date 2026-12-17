//
//  BaseTableViewHeaderFooterView.swift
//  MossClientUI
//

import UIKit

open class BaseTableViewHeaderFooterView: UITableViewHeaderFooterView {

    public override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        setupSubviews()
        buildConstraints()
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    open override func updateConfiguration(using state: UIViewConfigurationState) {
        backgroundConfiguration = UIBackgroundConfiguration.clear()
    }

    public static var reuseIdentifier: String {
        return Self.description()
    }

    open func setupSubviews() {}

    open func buildConstraints() {}

}
