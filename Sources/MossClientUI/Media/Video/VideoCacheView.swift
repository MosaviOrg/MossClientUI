//
//  VideoCacheView.swift
//  MossClientUI
//

import UIKit
import Foundation
import SnapKit
import MossKit

public protocol VideoCacheViewDelegate: AnyObject {
    func cacheViewDidClose()
}

public class VideoCacheView: BaseView {

    public weak var delegate: VideoCacheViewDelegate?

    public init() {
        super.init(frame: .init(origin: .zero, size: SCREEN_SIZE))
        backgroundColor = UIColor.clientUI("Black_100")!.withAlphaComponent(0.5)
        updateUI()
    }

    public override init(frame: CGRect) {
        fatalError("init(coder:) has not been implemented")
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Video

    /// Video total size: byte
    var videoTotalSize: Int64 = 0

    /// Video cache size: byte
    var videoCacheSize: Int64 = 0

    var videoCacheProgress: Int {
        if videoTotalSize == 0 {
            return 0
        }
        return Int(Double(videoCacheSize) / Double(videoTotalSize) * 100)
    }

    public func updateProgress(loadedLength: Int64, totalLength: Int64) {
        videoTotalSize = totalLength
        videoCacheSize = loadedLength
        updateUI()
    }

    private func updateUI() {
        // trans to "100.1 M / 500.0 M"
        let videoTotalSizeMB = Double(videoTotalSize) / (1000.0 * 1000.0)
        let videoCacheSizeMB = Double(videoCacheSize) / (1000.0 * 1000.0)

        // Format as a string with one decimal place
        let totalSizeString = String(format: "%.1f M", videoTotalSizeMB)
        let cacheSizeString = String(format: "%.1f M", videoCacheSizeMB)

        let resultString = "\(cacheSizeString) / \(totalSizeString)"
        progressLabel.text = resultString
        progressView.animateProgress(to: Float(videoCacheProgress))
    }

    // MARK: Action
    @objc private func closeButtonAction() {
        delegate?.cacheViewDidClose()
        delegate = nil
    }

    public func showInView(view: UIView) {
        view.addSubview(self)
    }

    // MARK: UI
    let progressViewWH = 80.0
    public override func setupSubviews() {
        addSubview(closeButton)
        addSubview(containerView)
        containerView.addSubview(progressView)
        containerView.addSubview(progressLabel)
        containerView.addSubview(tipLabel)
    }

    public override func buildConstraints() {
        closeButton.snp.makeConstraints { make in
            make.width.height.equalTo(24)
            make.left.equalToSuperview().offset(16)
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top + 12)
        }
        containerView.snp.makeConstraints { make in
            make.width.equalTo(240.0)
            make.center.equalToSuperview()
            make.top.equalTo(progressView)
            make.bottom.equalTo(tipLabel)
        }
        progressView.snp.makeConstraints { make in
            make.width.height.equalTo(progressViewWH)
            make.centerX.equalToSuperview()
            make.bottom.equalTo(progressLabel.snp.top).offset(-16)
        }
        progressLabel.snp.makeConstraints { make in
            make.width.equalToSuperview()
            make.height.equalTo(24.0)
            make.bottom.equalTo(tipLabel.snp.top).offset(-4)
            make.centerX.equalToSuperview()
        }
        tipLabel.snp.makeConstraints { make in
            make.width.equalToSuperview()
            make.height.equalTo(40.0)
            make.bottom.centerX.equalToSuperview()
        }
    }

    lazy var closeButton: CustomButton = {
        let button = CustomButton()
        button.image = UIImage.clientUI("close_24")
        button.addTarget(self, action: #selector(closeButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var containerView: UIView = {
        return UIView()
    }()

    lazy var progressView: CircularProgressView = {
        let size: CGSize = .init(width: progressViewWH, height: progressViewWH)
        return CircularProgressView(frame: .init(origin: .zero, size: size))
    }()

    lazy var progressLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleLarge)
        label.textColor = UIColor.clientUI("White_100")!
        label.text = "0.0 M / 0.0 M"
        label.textAlignment = .center
        return label
    }()

    lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = UIColor.clientUI("White_100")!
        label.text = "Please do not switch the app to desktop or kill the app"
        label.numberOfLines = 2
        label.textAlignment = .center
        return label
    }()
}
