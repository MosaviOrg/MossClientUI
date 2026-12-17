//
//  WarningTipsView.swift
//  MossClientUI
//

import UIKit
import MossKit
import SnapKit

/// Warning tip with an orange exclamation mark
public class WarningTipsView: BaseView {
    private let warningText: String

    public init(text: String) {
        self.warningText = text
        super.init(frame: .zero)
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - layout
    public override func setupSubviews() {
        self.backgroundColor = UIColor.clientUI("Warning1")!
        self.layer.cornerRadius = 4
        addSubview(tipsLabel)
        addSubview(tipsImageView)
    }

    public override func buildConstraints() {
        tipsImageView.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.width.height.equalTo(20)
            make.left.equalToSuperview().inset(10)
        }
        tipsLabel.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(16)
            make.left.equalTo(tipsImageView.snp.right).offset(10)
            make.right.equalToSuperview().inset(10)
        }
    }

    // MARK: - UI
    lazy var tipsLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.clientUI("Gray13")!
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.numberOfLines = 0  // Support multiple lines
        label.lineBreakMode = .byWordWrapping  // Wrap by word
        label.text = warningText
        return label
    }()

    lazy var tipsImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage.clientUI("warning_20")!
        return imageView
    }()
}
