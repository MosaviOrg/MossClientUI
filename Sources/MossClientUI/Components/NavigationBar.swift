//
//  NavigationBar.swift
//  MossClientUI
//

import UIKit
import SnapKit
import MossKit

public class NavigationBar: UIView {

    public var title: String? {
        didSet {
            titleLabel.text = title
        }
    }

    public var disableDoneButton: Bool = false {
        didSet {
            doneButton.isEnabled = !disableDoneButton
            doneButton.backgroundColor = disableDoneButton ? UIColor.clientUI("bg-color-component")! : UIColor.clientUI("Brand7")!
            doneButton.titleColor = disableDoneButton ? UIColor.clientUI("text-color-disabled")! : UIColor.clientUI("White_100")!
        }
    }

    // MARK: Init
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
        buildConstraints()
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: UI
    private func setupSubviews() {
        addSubview(contentView)
        contentView.addSubview(cancelButton)
        contentView.addSubview(titleLabel)
        contentView.addSubview(doneButton)
        contentView.addSubview(separatorLine)
    }

    private func buildConstraints() {
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        cancelButton.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(16)
        }
        titleLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        doneButton.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
        }
        doneButton.titleLabel?.snp.makeConstraints({ make in
            make.horizontalEdges.equalToSuperview().inset(8)
            make.verticalEdges.equalToSuperview().inset(3)
        })
        separatorLine.snp.makeConstraints { make in
            make.left.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var contentView: UIView = {
        return UIView()
    }()
    public lazy var cancelButton: CustomButton = {
        let button = CustomButton()
        button.titleFont = .pingFangSemibold(ofSize: .titleMedium)
        button.titleColor = UIColor.clientUI("text-color-secondary")!
        button.titleText = String.clientUI("universal_cancel_button")
        button.hitTestEdgeInsets = .init(top: -8, left: -8, bottom: -8, right: -8)
        button.sizeToFit()
        return button
    }()
    public lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleLarge)
        label.textColor = UIColor.clientUI("text-color-secondary")!
        return label
    }()
    public lazy var doneButton: CustomButton = {
        let button = CustomButton()
        button.titleFont = .pingFangSemibold(ofSize: .titleMedium)
        button.titleColor = UIColor.clientUI("White_100")!
        button.titleText = String.clientUI("universal_done_button")
        button.backgroundColor = UIColor.clientUI("Brand7")!
        button.layer.cornerRadius = 4
        button.hitTestEdgeInsets = .init(top: -8, left: -8, bottom: -8, right: -8)
        button.sizeToFit()
        return button
    }()
    public lazy var separatorLine: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.clientUI("component-stroke")!
        view.isHidden = true
        return view
    }()
}
