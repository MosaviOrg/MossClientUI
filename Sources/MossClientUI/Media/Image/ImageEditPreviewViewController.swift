//
//  ImageEditPreviewViewController.swift
//  MossClientUI
//

import UIKit
import MossClientCore
import SnapKit
import SDWebImage
import NXNavigationExtension
import MossKit

/// Generic image preview and replacement page
public class ImageEditPreviewViewController: BaseViewController {

    public typealias EditFinishBlock = ((UIImage) -> Void)
    public var finishBlock: EditFinishBlock?

    // MARK: Init
    public enum TargetImageSize {
        case avatar
        case momentsBackground

        public var size: CGSize {
            switch self {
            case .avatar:
                return .init(width: 512, height: 512)
            case .momentsBackground:
                return .init(width: 1080, height: 1080)
            }
        }
    }

    let pictureURL: URL?
    let defaultImage: UIImage
    /// Size spec used when replacing the image; nil means no resize
    let targetImageSize: TargetImageSize?

    public init(pictureURL: URL?, defaultImage: UIImage, targetImageSize: TargetImageSize? = nil) {
        self.pictureURL = pictureURL
        self.defaultImage = defaultImage
        self.targetImageSize = targetImageSize
        super.init(nibName: nil, bundle: nil)
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        MSLogger.info("ImageEditPreviewViewController deinit")
    }

    // MARK: Life cycle
    public override func viewDidLoad() {
        super.viewDidLoad()

        navigationItem.title = String.clientUI("image_preview_title")
        view.backgroundColor = .black
        updateAvatar()
    }

    public override func setupSubviews() {
        view.addSubview(zoomView)
        navigationItem.setRightBarButton(UIBarButtonItem(customView: moreButton), animated: false)
    }

    public var disableEdit: Bool = false {
        didSet {
            moreButton.isHidden = disableEdit
        }
    }

    public func updateAvatar(avatarImage: UIImage? = nil) {
        if avatarImage != nil {
            imageView.image = avatarImage
            layoutImageView()
            return
        }
        imageView.sd_setImage(with: pictureURL, placeholderImage: defaultImage) { [weak self] _, _, _, _ in
            self?.layoutImageView()
        }
        layoutImageView()
    }

    private func layoutImageView() {
        let imageWH = min(view.width, view.height)
        imageView.size = .init(width: imageWH, height: imageWH)
        imageView.center = view.center
        zoomView.frame = view.bounds
        zoomView.updateImageView(imageView: imageView)
    }

    // MARK: Subviews
    private var sheetVC: PhotoSelectSheetViewController?
    @objc private func moreButtonAction() {
        var config = PhotoSelectSheetViewController.Configuration.default()
        config.enableTakePhoto = true
        config.enableAlbum = true
        config.enableSave = true
        config.savedImage = imageView.image
        config.targetImageSize = targetImageSize?.size
        let sheetVC = PhotoSelectSheetViewController(config: config)
        sheetVC.delegate = self
        self.sheetVC = sheetVC
        self.present(sheetVC, animated: true)
    }

    lazy var moreButton: UIButton = {
        let button = UIButton(type: .custom)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setImage(UIImage.clientUI("more_24")!, for: .normal)
        button.hitTestEdgeInsets = .init(top: -8, left: -8, bottom: -8, right: -8)
        button.addTarget(self, action: #selector(moreButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var imageView: UIImageView = {
        return UIImageView()
    }()

    lazy var zoomView: ImageZoomView = {
        let zoomView = ImageZoomView(frame: view.bounds)
        zoomView.enableLongPress = true
        return zoomView
    }()
}

extension ImageEditPreviewViewController: PhotoSelectSheetViewControllerDelegate {
    public func didSelectedImage(_ image: UIImage) {
        finishBlock?(image)
    }
}

/// ProfileEditAvatar setup UI because vc always be dark
extension ImageEditPreviewViewController {
    public override var nx_navigationBarBackgroundColor: UIColor? {
        return UIColor.clientUI("Black_100")!
    }
    // Use white back icon
    public override var nx_backButtonCustomView: UIView? {
        return CustomButton(image: UIImage.clientUI("back_white_24")!)
    }
    public override var nx_titleTextAttributes: [NSAttributedString.Key: Any]? {
        return [
            .font: UIFont.pingFangSemibold(ofSize: .titleLarge),
            .foregroundColor: UIColor.clientUI("White_100")!
        ]
    }
}
