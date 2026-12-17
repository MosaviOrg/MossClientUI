//
//  AvatarView.swift
//  MossClientUI
//

import UIKit
import SnapKit
import SDWebImage

public class AvatarView: BaseView {
    public enum AvatarScene {
        case user
        case group
        case channel

        var placeholderImage: UIImage {
            switch self {
            case .user:
                return UIImage.clientUI("default_avatar")!
            case .group:
                return UIImage.clientUI("default_group_avatar")!
            case .channel:
                return UIImage.clientUI("default_channel_avatar")!
            }
        }
    }

    public override func setupSubviews() {
        backgroundColor = UIColor.clientUI("Gray4")!
        layer.cornerRadius = 4.0
        layer.masksToBounds = true
        addSubview(imageView)
    }

    public override func buildConstraints() {
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    public var avatarURL: URL? {
        didSet {
            setImage(with: avatarURL, scene: .user)
        }
    }

    public var groupAvatarURL: URL? {
        didSet {
            setImage(with: groupAvatarURL, scene: .group)
        }
    }

    public var channelAvatarURL: URL? {
        didSet {
            setImage(with: channelAvatarURL, scene: .channel)
        }
    }

    public func setImage(with url: URL?, scene: AvatarScene) {
        imageView.sd_setImage(with: url, placeholderImage: scene.placeholderImage)
    }

    public func setLocalImage(_ image: UIImage?, scene: AvatarScene) {
        imageView.image = image ?? scene.placeholderImage
    }

    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.image = UIImage.clientUI("default_avatar")
        return imageView
    }()
}
