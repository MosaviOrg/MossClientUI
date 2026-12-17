//
//  NoShowAgainView.swift
//  MossClientUI
//

import MossKit
import SnapKit

public class NoShowAgainView: BaseView {

    public override func setupSubviews() {
        addSubview(contentView)
        contentView.addSubview(checkButton)
        contentView.addSubview(titleLabel)
    }

    public override func buildConstraints() {
        contentView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.left.equalTo(checkButton)
            make.right.equalTo(titleLabel)
            make.centerX.equalToSuperview()
        }
        checkButton.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.centerY.equalToSuperview()
            make.width.height.equalTo(20.0)
        }
        titleLabel.snp.makeConstraints { make in
            make.left.equalTo(checkButton.snp.right).offset(8)
            make.centerY.equalToSuperview()
            make.right.equalToSuperview()
        }
    }

    lazy var contentView: UIView = {
        return UIView()
    }()

    public lazy var checkButton: CustomButton = {
        let button = CustomButton()
        button.image = UIImage.clientUI("checkbox_unselected")
        button.setImage(UIImage.clientUI("checkbox_selected"), for: .selected)
        button.addActionBlock { _ in
            button.isSelected.toggle()
        }
        button.hitTestEdgeInsets = .init(top: -8, left: -8, bottom: -8, right: -8)
        return button
    }()

    public lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = UIColor.clientUI("text-color-secondary")!
        label.text = String.clientUI("universal_disclaimer_third_party_service_popup_noshow_again")
        return label
    }()
}
