//
//  MossSearchBar.swift
//  MossClientUI
//

import UIKit
import MossKit
import SnapKit

@MainActor
public protocol MossSearchBarDelegate: AnyObject {
    func searchBar(_ searchBar: MossSearchBar, textDidChange searchText: String)
    func searchBarCancelButtonClicked(_ searchBar: MossSearchBar)
    func searchBarSearchButtonClicked(_ searchBar: MossSearchBar)
}

/// Unified search bar that manages the layout of the text field and cancel button on its own.
public final class MossSearchBar: UIView {
    public weak var delegate: MossSearchBarDelegate?

    public let searchTextField = UISearchTextField()

    public var text: String? {
        get { searchTextField.text }
        // Consistent with UISearchBar, programmatic assignment does not trigger the text-change callback.
        set { searchTextField.text = newValue }
    }

    public var placeholder: String? {
        get { searchTextField.placeholder }
        set { searchTextField.placeholder = newValue }
    }

    public var showsCancelButton: Bool {
        get { isShowingCancelButton }
        set { setShowsCancelButton(newValue, animated: false) }
    }

    private let cancelButton = UIButton(type: .system)
    private var isShowingCancelButton = false

    // MARK: - Lifecycle

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupStyle()
        setupSubviews()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupStyle()
        setupSubviews()
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        applySearchTextFieldStyle()
        applyCancelButtonTitle()
    }

    // MARK: - First Responder

    // Keeps the entry point for callers to manage the keyboard through the search bar; the actual first responder is the text field.
    public override var canBecomeFirstResponder: Bool { searchTextField.canBecomeFirstResponder }
    public override var canResignFirstResponder: Bool { searchTextField.canResignFirstResponder }
    public override var isFirstResponder: Bool { searchTextField.isFirstResponder }

    @discardableResult
    public override func becomeFirstResponder() -> Bool {
        return searchTextField.becomeFirstResponder()
    }

    @discardableResult
    public override func resignFirstResponder() -> Bool {
        return searchTextField.resignFirstResponder()
    }

    // MARK: - Public

    public func setShowsCancelButton(_ showsCancelButton: Bool, animated: Bool) {
        applyCancelButtonTitle()
        guard isShowingCancelButton != showsCancelButton else { return }

        // When the page already has a 0.25 s search transition, share the outer animation so an inner animation does not change callback timing.
        let usesOwnAnimation = animated && UIView.inheritedAnimationDuration == 0
        if usesOwnAnimation {
            layoutIfNeeded()
        }

        isShowingCancelButton = showsCancelButton
        updateSearchTextFieldConstraints()
        cancelButton.isUserInteractionEnabled = showsCancelButton

        if usesOwnAnimation {
            UIView.animate(withDuration: 0.25) {
                self.cancelButton.alpha = showsCancelButton ? 1.0 : 0.0
                self.layoutIfNeeded()
            }
        } else if !animated {
            UIView.performWithoutAnimation {
                self.cancelButton.alpha = showsCancelButton ? 1.0 : 0.0
                self.layoutIfNeeded()
            }
        } else {
            cancelButton.alpha = showsCancelButton ? 1.0 : 0.0
        }
    }

    /// Public refresh entry point for external callers to invoke after a state change
    public func refreshTextFieldStyle() {
        applySearchTextFieldStyle()
    }

    // MARK: - Setup

    private func setupStyle() {
        backgroundColor = UIColor.clientUI("bg-color-page")!
        tintColor = UIColor.clientUI("Friend3")!
        placeholder = String.clientUI("universal_search")

        let textField = searchTextField
        textField.font = .pingFangSemibold(ofSize: .titleMedium)
        textField.textColor = UIColor.clientUI("text-color-primary")!
        textField.returnKeyType = .search
        textField.enablesReturnKeyAutomatically = true
        textField.clearButtonMode = .always
        textField.delegate = self
        textField.addTarget(self, action: #selector(textDidChange), for: .editingChanged)

        cancelButton.titleLabel?.font = .systemFont(ofSize: 17.0)
        cancelButton.setTitleColor(UIColor.clientUI("Friend3")!, for: .normal)
        cancelButton.addTarget(self, action: #selector(cancelButtonClicked), for: .touchUpInside)
        cancelButton.alpha = 0.0
        cancelButton.isUserInteractionEnabled = false
        cancelButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        applySearchTextFieldStyle()
        applyCancelButtonTitle()
    }

    private func setupSubviews() {
        addSubview(searchTextField)
        addSubview(cancelButton)
        updateSearchTextFieldConstraints()
        // The button keeps a 44 pt tall tap area.
        cancelButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(8.0)
            make.centerY.equalToSuperview()
            make.height.equalTo(44.0)
        }
    }

    private func updateSearchTextFieldConstraints() {
        // Replace the old constraints when toggling the cancel button; the text field has a fixed height of 32 and its trailing edge follows the button state.
        searchTextField.snp.remakeConstraints { make in
            make.leading.equalToSuperview().offset(8.0)
            make.centerY.equalToSuperview()
            make.height.equalTo(32.0)
            if showsCancelButton {
                make.trailing.equalTo(cancelButton.snp.leading).offset(-8.0)
            } else {
                make.trailing.equalToSuperview().inset(8.0)
            }
        }
    }

    // MARK: - Style

    private func applySearchTextFieldStyle() {
        let textField = searchTextField
        textField.borderStyle = .none
        textField.background = nil
        textField.backgroundColor = UIColor.clientUI("bg-color-container")!
        textField.layer.cornerRadius = 4.0
        textField.layer.masksToBounds = true
    }

    private func applyCancelButtonTitle() {
        // Read the cancel title for the SDK's current language on every refresh.
        let localizedTitle = String.clientUI("universal_cancel_button")
        cancelButton.setTitle(localizedTitle, for: .normal)
    }

    // MARK: - Action

    @objc private func textDidChange() {
        // Use the native editingChanged so IME composition and the clear button keep UITextField event semantics.
        delegate?.searchBar(self, textDidChange: searchTextField.text ?? "")
    }

    @objc private func cancelButtonClicked() {
        // Clearing text, exiting search and dismissing the keyboard are still handled by the page, preserving the original call order.
        delegate?.searchBarCancelButtonClicked(self)
    }
}

// MARK: - UITextFieldDelegate

extension MossSearchBar: UITextFieldDelegate {
    public func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        // The member search page keeps the keyboard, while pages such as contacts dismiss it themselves; the component does not resign uniformly.
        delegate?.searchBarSearchButtonClicked(self)
        return false
    }
}
