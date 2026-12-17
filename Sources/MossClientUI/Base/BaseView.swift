//
//  BaseView.swift
//  MossClientUI
//

import UIKit

open class BaseView: UIView {

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
        buildConstraints()
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    open func setupSubviews() {}

    open func buildConstraints() {}
}
