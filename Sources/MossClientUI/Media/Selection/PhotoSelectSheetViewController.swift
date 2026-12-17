//
//  PhotoSelectSheetViewController.swift
//  MossClientUI
//

import UIKit
import MossClientCore
import SheetViewController
import MossKit

public protocol PhotoSelectSheetViewControllerDelegate: AnyObject {
    func didSelectedImage(_ image: UIImage)
    func didSelectedVideo(_ videoURL: URL)
}

public extension PhotoSelectSheetViewControllerDelegate {
    func didSelectedImage(_ image: UIImage) {}
    func didSelectedVideo(_ videoURL: URL) {}
}

/// Image picker sheet used on the sign-up page, avatar page and image preview, providing the following features
/// - Take a photo
/// - Choose from the photo library
/// - Crop the image (after taking a photo or choosing from the library)
/// - Save the image (`savedImage` must be passed in)
public class PhotoSelectSheetViewController: SheetViewController {

    public weak var delegate: PhotoSelectSheetViewControllerDelegate?

    // MARK: Configuration
    public struct Configuration {
        public weak var fromViewController: UIViewController?
        public var enableTakePhoto: Bool = false
        public var enableAlbum: Bool = false
        public var enableAlbumVideo: Bool = false
        public var enableEditing: Bool = true

        /// Must set `savedImage` if `enableSave` is true
        public var enableSave: Bool = false
        /// Must set `savedImage` if `enableQRCode` is true
        public var enableQRCode: Bool = false
        /// Handles the content after the user chooses to scan the QR code; no business navigation is performed when not configured.
        public var handleQRCodeContent: ((String) -> Void)?
        /// `savedImage` cann't be nil if `enableAlbum` is true
        public var savedImage: UIImage?
        /// Target pixel size before returning the selected image; nil means no resize
        public var targetImageSize: CGSize?

        public init(
            fromViewController: UIViewController? = nil,
            enableTakePhoto: Bool = false,
            enableAlbum: Bool = false,
            enableAlbumVideo: Bool = false,
            enableEditing: Bool = true,
            enableSave: Bool = false,
            enableQRCode: Bool = false,
            handleQRCodeContent: ((String) -> Void)? = nil,
            savedImage: UIImage? = nil,
            targetImageSize: CGSize? = nil
        ) {
            self.fromViewController = fromViewController
            self.enableTakePhoto = enableTakePhoto
            self.enableAlbum = enableAlbum
            self.enableAlbumVideo = enableAlbumVideo
            self.enableEditing = enableEditing
            self.enableSave = enableSave
            self.enableQRCode = enableQRCode
            self.handleQRCodeContent = handleQRCodeContent
            self.savedImage = savedImage
            self.targetImageSize = targetImageSize
        }

        public static func `default`() -> Self {
            var config = Configuration()
            config.fromViewController = Responder.topViewController
            return config
        }
    }

    // MARK: - Init

    deinit {
        MSLogger.info("PhotoSelectSheetViewController deinit")
    }

    private var config: Configuration
    @MainActor public required init(config: Configuration) {
        self.config = config
        super.init(with: "", message: "", alignmentType: .bottom, actionType: .inner) { configuration in
            configuration.outerSpacing = .zero
            configuration.outerHeaderTopSpacing = 10
            configuration.innerHeaderSpacing = .zero
            configuration.innerActionSpacing = .init(width: 0, height: SAFE_AREA_INSETS.bottom + 8)

            configuration.backgroundColor = UIColor.clientUI("bg-color-bottom-container")!
            configuration.actionBackgroundColor = UIColor.clientUI("bg-color-bottom-container")!
            configuration.separatorColor = UIColor.clientUI("bg-color-bottom-background")!
            configuration.actionTextColor = UIColor.clientUI("text-color-primary")!
            configuration.headerTextAlignment = .left
            configuration.messageTextAlignment = .left
            return configuration
        }
    }

    @MainActor public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @MainActor public required init(with title: String?, message: String?, alignmentType: SheetAlignmentType, actionType: SheetActionType, modifier: ContainerConfigurationModifier? = nil) {
        fatalError("init(with:message:alignmentType:actionType:modifier:) has not been implemented")
    }

    // MARK: Life cycle
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupSubviews()
    }

    private func setupSubviews() {
        if config.enableTakePhoto {
            self.addItemView(
                title: String.clientUI("media_upload_camera"),
                dismissAnimated: false
            ) { [weak self] in
                self?.openCamera()
            }
        }
        if config.enableAlbum {
            self.addItemView(
                title: String.clientUI("media_upload_album"),
                dismissAnimated: false
            ) { [weak self] in
                self?.openAlbum()
            }
        }
        if config.enableSave && config.savedImage != nil {
            self.addItemView(title: String.clientUI("image_preview_save_photo")) { [weak self] in
                self?.saveImage()
            }
        }
        let hasQRCode = config.savedImage?.containsQRCode() == true
        if config.enableQRCode && hasQRCode {
            self.addItemView(
                title: String.clientUI("image_preview_qr_code"),
                dismissAnimated: false
            ) { [weak self] in
                self?.scanQRCode()
            }
        }
        self.addSeparatorView()
        self.addCancelItemView()
    }

    // MARK: - private

    private func scanQRCode() {
        guard let image = config.savedImage else { return }
        guard let qrCodeContent = image.qrCodeContent() else {
            return
        }
        config.handleQRCodeContent?(qrCodeContent)
    }

    private var saveAlert: MSAlert?
    private func saveImage() {
        guard let savedImage = config.savedImage else { return }
        saveAlert = MSAlert.loadingToast(from: self)
        saveAlert?.presentAlert()
        let topVC = Responder.topViewController
        UIImage.saveImageToPhotosAlbum(image: savedImage) { [weak self] success, error in
            guard let self else { return }
            saveAlert?.dismissAlert()
            saveAlert = nil
            if error != nil || success == false {
                MSLogger.error("PhotoSelectSheetViewController savedImage error: \(String(describing: error))")
                MSAlert.showSaveFailedToast(from: topVC)
            } else {
                MSAlert.showSaveSuccessToast(from: topVC)
            }
        }
    }

    private var cameraManager: CameraManager?
    private func openCamera() {
        if ClientUIEnvironment.canOpenCamera() == false {
            return
        }
        if UIDevice.isSimulator {
            return
        }
        var configuration = CameraManagerConfiguration()
        configuration.fromViewController = self.config.fromViewController
        configuration.allowsEditing = self.config.enableEditing
        configuration.targetImageSize = self.config.targetImageSize
        configuration.finishBlock = { [weak self] image in
            self?.cameraManager = nil
            if let image {
                self?.delegate?.didSelectedImage(image)
            }
        }
        let manager = CameraManager.default(configuration: configuration)
        self.cameraManager = manager
        manager.presentCamera()
    }

    private var albumManager: AlbumManager?
    private func openAlbum() {
        var configuration = AlbumManagerConfiguration()
        configuration.fromViewController = self.config.fromViewController
        configuration.allowsEditing = self.config.enableEditing
        configuration.allowsVideo = self.config.enableAlbumVideo
        configuration.targetImageSize = self.config.targetImageSize
        configuration.finishBlock = { [weak self] image, video in
            self?.albumManager = nil
            if let video {
                self?.delegate?.didSelectedVideo(video)
            }
            if let image {
                self?.delegate?.didSelectedImage(image)
            }
        }
        let manager = AlbumManager.default(configuration: configuration)
        self.albumManager = manager
        if configuration.allowsVideo {
            manager.presentUIImagePicker()
        } else {
            manager.presentPHPicker()
        }
    }
}
