//
//  LoadingImageView.swift
//  MossClientUI
//

import UIKit
import MossClientCore
import MossClientNet
import Lottie
import MossKit
import SDWebImage
import SnapKit

public class LoadingImageView: BaseView {

    public enum Status {
        case loading
        case failed
        case success
    }

    private let loadingAnimationFilePath: String

    /// The animation file is managed by the host; pass the current brand's Lottie file path when creating the view.
    public init(frame: CGRect = .zero, loadingAnimationFilePath: String) {
        self.loadingAnimationFilePath = loadingAnimationFilePath
        super.init(frame: frame)
        self.backgroundColor = UIColor.clientUI("bg-color-secondarycontainer-active")!
        self.contentMode = .scaleAspectFill
        self.clipsToBounds = true
        self.layer.cornerRadius = 4.0
        setupSubviews()
        buildConstraints()
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public var status: Status = .loading {
        didSet {
            updateStatus()
        }
    }

    public func setImage(with url: URL?) {
        status = .loading
        setRemoteImage(with: url)
    }

    private func setRemoteImage(with displayURL: URL?) {
        msgImageView.sd_setImage(with: displayURL) { [weak self] image, error, _, url in
            guard let self else { return }
            guard displayURL == url else {
                return
            }
            if image != nil && error == nil {
                status = .success
            } else {
                status = .failed
                MSLogger.error("LoadingImageView set image failed: \(String(describing: error))")
            }
        }
    }

    public func setLocalImage(with url: URL?,
                              placeholderImage: UIImage? = nil,
                              context: [SDWebImageContextOption: Any]? = nil) {
        let thumbnailSize = CGSize(width: 320, height: 320)
        let context = context ?? [
            .imageThumbnailPixelSize: thumbnailSize
        ]
        msgImageView.sd_setImage(with: url, placeholderImage: placeholderImage, context: context)
        status = .success
    }

    public func prepareForReuse() {
        msgImageView.image = nil
        imgLoadView.stop()
    }

    private func updateStatus() {
        switch status {
        case .success:
            msgImageView.isHidden = false
            imgFailedView.isHidden = true
            imgLoadView.isHidden = true
            imgLoadView.stop()
        case .loading:
            msgImageView.isHidden = true
            imgFailedView.isHidden = true
            imgLoadView.isHidden = false
            imgLoadView.play()
        case .failed:
            msgImageView.isHidden = true
            imgFailedView.isHidden = false
            imgLoadView.isHidden = true
            imgLoadView.stop()
        }
    }

    // MARK: - UI

    public override func setupSubviews() {
        addSubview(msgImageView)
        addSubview(imgLoadView)
        addSubview(imgFailedView)
    }

    public override func buildConstraints() {
        msgImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        imgLoadView.snp.makeConstraints { make in
            make.width.height.equalTo(48)
            make.center.equalToSuperview()
        }
        imgFailedView.snp.makeConstraints { make in
            make.edges.equalTo(imgLoadView)
        }
    }

    public lazy var msgImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()

    lazy var imgLoadView: LottieAnimationView = {
        let view = LottieAnimationView(filePath: loadingAnimationFilePath)
        view.loopMode = .loop
        view.contentMode = .scaleAspectFit
        return view
    }()

    lazy var imgFailedView: UIImageView = {
        let imageView = UIImageView(image: UIImage.clientUI("image_load_failed")!)
        imageView.isHidden = true
        return imageView
    }()
}
