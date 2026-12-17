//
//  KeyPairCopyView.swift
//  MossClientUI
//

import UIKit
import UniformTypeIdentifiers
import MossKit
import SnapKit
import MossNostrKit

public class KeyPairCopyView: UIView {
    public enum KeyPairCopyViewType {
        case `public`
        case `private`
    }
    public var keyPair: KeyPair? {
        didSet {
            updateKeyLabel()
        }
    }
    public var publicKey: PublicKey? {
        didSet {
            updateKeyLabel()
        }
    }
    let viewType: KeyPairCopyViewType
    var privateHex: String {
        if let keyPair {
            return keyPair.privateKeyHex
        }
        return ""
    }
    var nsec: String {
        if let keyPair {
            return keyPair.nsec
        }
        return ""
    }
    var publicHex: String {
        if let keyPair {
            return keyPair.publicKeyHex
        }
        if let publicKey {
            return publicKey.hex
        }
        return ""
    }
    var npub: String {
        if let keyPair {
            return keyPair.npub
        }
        if let publicKey {
            return publicKey.npub
        }
        return ""
    }

    // MARK: Init
    public init(keyPair pair: KeyPair?, viewType type: KeyPairCopyViewType) {
        self.keyPair = pair
        self.viewType = type
        super.init(frame: .zero)
        initUI()
    }

    public init(publicKey: PublicKey?) {
        self.publicKey = publicKey
        self.viewType = .public
        super.init(frame: .zero)
        initUI()
    }

    private func initUI() {
        setupSubviews()
        buildConstaints()
        updateKeyLabel()
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupSubviews() {
        addSubview(leftContainer)
        leftContainer.addSubview(keyLabel)
        if viewType == .private {
            leftContainer.addSubview(eyeButton)
        }
        addSubview(copyButton)
    }

    private func buildConstaints() {
        copyButton.snp.makeConstraints { make in
            make.width.height.equalTo(44)
            make.top.right.bottom.equalToSuperview()
        }
        leftContainer.snp.makeConstraints { make in
            make.left.top.bottom.equalToSuperview()
            make.right.equalTo(copyButton.snp.left).offset(-4)
        }
        keyLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(8)
            make.centerY.equalToSuperview()
            make.right.equalTo(viewType == .private ? eyeButton.snp.left : leftContainer).offset(-8)
        }
        if viewType == .private {
            eyeButton.snp.makeConstraints { make in
                make.width.height.equalTo(24)
                make.right.equalToSuperview().offset(-8)
                make.centerY.equalToSuperview()
            }
        }
    }

    // MARK: Action
    private var isEyeOpen: Bool = false
    private var isShowingHex: Bool = false
    @objc private func eyeButtonAction() {
        isEyeOpen = !isEyeOpen
        updateKeyLabel()
        eyeButton.setImage(isEyeOpen ? UIImage.clientUI("eye_open_24")! : UIImage.clientUI("eye_close_24")!, for: .normal)
    }

    @objc private func copyButtonAction() {
        Self.cancelPreviousPerformRequests(withTarget: self)
        // Copy the key in the format currently displayed
        if viewType == .public {
            UIPasteboard.general.string = isShowingHex ? publicHex : npub
        } else {
            copyPrivateKey(isShowingHex ? privateHex : nsec)
        }
        MSAlert.showCopiedToast()
        copyButton.setImage(UIImage.clientUI("copied_44")!, for: .normal)
        self.perform(#selector(revertCopyButton), with: nil, afterDelay: 2.5)
    }

    @objc private func containerTapAction() {
        // Toggle the hex display state without copying
        isShowingHex = !isShowingHex
        updateKeyLabel()
    }

    /// Keeps the private key on this device only and clears it from the pasteboard after 120 seconds.
    private func copyPrivateKey(_ value: String) {
        UIPasteboard.general.setItems(
            [[UTType.plainText.identifier: value]],
            options: [
                .localOnly: true,
                .expirationDate: Date().addingTimeInterval(120)
            ]
        )
    }

    private func updateKeyLabel() {
        if viewType == .public {
            keyLabel.text = isShowingHex ? publicHex : npub
        } else {
            if isShowingHex {
                keyLabel.text = privateHex
                keyLabel.lineBreakMode = .byTruncatingMiddle
            } else if isEyeOpen {
                keyLabel.text = nsec
                keyLabel.lineBreakMode = .byTruncatingMiddle
            } else {
                let nsec = nsec
                guard !nsec.isEmpty else {
                    keyLabel.text = nsec
                    return
                }
                let prefix = Nostr.privateKeyPrefix
                let replacementString = String(repeating: "*", count: nsec.count - prefix.count)
                keyLabel.text = prefix + replacementString
                keyLabel.lineBreakMode = .byCharWrapping
            }
        }
    }

    @objc private func revertCopyButton() {
        copyButton.setImage(UIImage.clientUI("copy_44")!, for: .normal)
    }

    // MARK: Subview
    lazy var leftContainer: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.clientUI("bg-color-brand-light")!
        view.layer.cornerRadius = 6
        let tap = UITapGestureRecognizer(target: self, action: #selector(containerTapAction))
        tap.numberOfTapsRequired = 5
        view.addGestureRecognizer(tap)
        return view
    }()
    lazy var keyLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = UIColor.clientUI("text-color-primary")!
        label.lineBreakMode = .byTruncatingMiddle
        if viewType == .private {
            label.lineBreakMode = .byCharWrapping
        }
        return label
    }()
    lazy var eyeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage.clientUI("eye_close_24")!, for: .normal)
        button.addTarget(self, action: #selector(eyeButtonAction), for: .touchUpInside)
        return button
    }()
    lazy var copyButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage.clientUI("copy_44")!, for: .normal)
        button.addTarget(self, action: #selector(copyButtonAction), for: .touchUpInside)
        return button
    }()
}
