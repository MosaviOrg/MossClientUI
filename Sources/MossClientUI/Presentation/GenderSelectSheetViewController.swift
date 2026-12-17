//
//  GenderSelectSheetViewController.swift
//  MossClientUI
//

import UIKit
import SheetViewController
import SnapKit
import MossKit

public class GenderSelectSheetViewController: SheetViewController {

    public enum Gender: String {
        case none = ""
        case male
        case female
    }

    public typealias GenderSelectDoneBlock = ((Gender) -> Void)
    public var doneBlock: GenderSelectDoneBlock?

    private var genderType = Gender.none
    // MARK: Life cycle
    public static func `default`(genderType: Gender = .none) -> Self {
        let sheet = Self.init(with: String.clientUI("gender_selection_title"), message: "", alignmentType: .bottom, actionType: .none) { configuration in
            configuration.outerSpacing = .zero
            configuration.outerHeaderTopSpacing = 20
            configuration.innerActionSpacing = .zero
            configuration.innerContentSpacing = .init(width: 30, height: SAFE_AREA_INSETS.bottom + 28)
            configuration.innerHeaderSpacing = .init(width: -10, height: 10)

            configuration.backgroundColor = UIColor.clientUI("bg-color-bottom-container")!
            configuration.actionBackgroundColor = UIColor.clientUI("bg-color-bottom-container")!
            configuration.separatorColor = UIColor.clientUI("bg-color-bottom-background")!
            configuration.actionTextColor = UIColor.clientUI("text-color-primary")!
            configuration.headerTextColor = UIColor.clientUI("text-color-primary")!
            configuration.headerTextAlignment = .left
            configuration.messageTextAlignment = .left
            return configuration
        }
        sheet.genderType = genderType
        return sheet
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        setupSubviews()
        initSelection()
    }

    private func setupSubviews() {
        addView(maleView)
        addView(femaleView)
        addView(bottomView)
    }

    private func initSelection() {
        maleView.selected = genderType == .male
        femaleView.selected = genderType == .female
    }

    // MARK: Action
    private func saveButtonDidClicked() {
        if maleView.selected {
            genderType = .male
        } else if femaleView.selected {
            genderType = .female
        } else {
            genderType = .none
        }
        doneBlock?(genderType)
        self.dismiss(animated: true)
    }

    // MARK: Subview
    lazy var maleView: GenderSelectSheetCell = {
        let view = GenderSelectSheetCell()
        view.leftLabel.text = String.clientUI("gender_option_he")
        view.actionBlock = { [weak self] selected in
            if selected {
                self?.femaleView.selected = false
            }
        }
        view.snp.makeConstraints { make in
            make.height.equalTo(48)
        }
        return view
    }()
    lazy var femaleView: GenderSelectSheetCell = {
        let view = GenderSelectSheetCell()
        view.leftLabel.text = String.clientUI("gender_option_she")
        view.actionBlock = { [weak self] selected in
            if selected {
                self?.maleView.selected = false
            }
        }
        view.snp.makeConstraints { make in
            make.height.equalTo(48)
        }
        return view
    }()
    lazy var bottomView: GenderSelectSheetBottom = {
        let view = GenderSelectSheetBottom()
        view.cancelButton.addActionBlock { [weak self] _ in
            // cancel
            self?.dismiss(animated: true)
        }
        view.saveButton.addActionBlock { [weak self] _ in
            // save
            self?.saveButtonDidClicked()
        }
        view.snp.makeConstraints { make in
            make.height.equalTo(70)
        }
        return view
    }()
}

class GenderSelectSheetBottom: UIView {

    override func layoutSubviews() {
        super.layoutSubviews()

        addSubview(cancelButton)
        addSubview(saveButton)
        cancelButton.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(27)
            make.left.equalToSuperview().offset(-10)
            make.right.equalTo(saveButton.snp.left).offset(-20)
            make.height.equalTo(40)
        }
        saveButton.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(27)
            make.right.equalToSuperview().offset(10)
            make.width.equalTo(cancelButton)
            make.height.equalTo(40)
        }
    }

    lazy var cancelButton: CustomButton = {
        let button = CustomButton()
        button.backgroundColor = UIColor.clientUI("bg-color-secondarycontainer")!
        button.titleText = String.clientUI("universal_cancel_button")
        button.titleFont = .pingFangMedium(ofSize: 16)
        button.titleColor = UIColor.clientUI("Brand7")!
        button.cornerRadius = 4
        return button
    }()
    lazy var saveButton: CustomButton = {
        let button = CustomButton()
        button.backgroundColor = UIColor.clientUI("Brand7")!
        button.titleText = String.clientUI("universal_save_button")
        button.titleFont = .pingFangMedium(ofSize: 16)
        button.titleColor = UIColor.clientUI("White_100")!
        button.cornerRadius = 4
        return button
    }()
}

typealias GenderSelectSheetCellAction = ((Bool) -> Void)
class GenderSelectSheetCell: UIView {
    var selected = false {
        didSet {
            rightImageView.isHidden = !selected
        }
    }
    var actionBlock: GenderSelectSheetCellAction?

    override func layoutSubviews() {
        super.layoutSubviews()
        addSubview(leftLabel)
        addSubview(rightImageView)
        leftLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(8)
            make.centerY.equalToSuperview()
        }
        rightImageView.snp.makeConstraints { make in
            make.width.height.equalTo(24)
            make.right.equalToSuperview().offset(-8)
            make.centerY.equalToSuperview()
        }
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            guard let self else { return }
            self.selected = !self.selected
            self.actionBlock?(self.selected)
        }
        self.addGestureRecognizer(tap)
    }

    lazy var leftLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyLarge)
        label.textColor = UIColor.clientUI("text-color-primary")!
        return label
    }()
    lazy var rightImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage.clientUI("checkmark_24")!
        return imageView
    }()
}
