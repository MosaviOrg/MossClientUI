//
//  AlbumManager.swift
//  MossClientUI
//

import UIKit
import MossClientCore
import PhotosUI
import UniformTypeIdentifiers
import TOCropViewController
import MossKit

public struct AlbumManagerConfiguration {
    /// - Image: UIImage
    /// - Video: URL
    public typealias AlbumManagerConfigurationFinishBlock = ((UIImage?, URL?) -> Void)

    public var fromViewController: UIViewController?
    public var allowsEditing: Bool = false
    public var allowsVideo: Bool = false
    /// Target pixel size before returning images; nil means no resize. Videos are unaffected
    public var targetImageSize: CGSize?
    public var finishBlock: AlbumManagerConfigurationFinishBlock?

    public init(
        fromViewController: UIViewController? = nil,
        allowsEditing: Bool = false,
        allowsVideo: Bool = false,
        targetImageSize: CGSize? = nil,
        finishBlock: AlbumManagerConfigurationFinishBlock? = nil
    ) {
        self.fromViewController = fromViewController
        self.allowsEditing = allowsEditing
        self.allowsVideo = allowsVideo
        self.targetImageSize = targetImageSize
        self.finishBlock = finishBlock
    }

    public static func `default`() -> Self {
        var configuration = AlbumManagerConfiguration()
        configuration.fromViewController = Responder.topViewController
        return configuration
    }
}

public class AlbumManager: NSObject {
    // MARK: Init
    public static func `default`(configuration: AlbumManagerConfiguration? = nil) -> Self {
        if let configuration {
            let manager = Self.init(with: configuration)
            return manager
        }
        return Self.init(with: AlbumManagerConfiguration.default())
    }

    deinit {
        MSLogger.info("AlbumManager deinit")
    }
    private let configuration: AlbumManagerConfiguration
    public required init(with configuration: AlbumManagerConfiguration) {
        self.configuration = configuration
    }

    private var navigationController: UINavigationController?
    private var albumPicker: PHPickerViewController?
    private var cropController: TOCropViewController?
    private var didEnterCrop = false

    private func dismissAlbum(animted: Bool = true) {
        if let navigationController {
            navigationController.dismiss(animated: animted) {
                self.navigationController = nil
                self.albumPicker = nil
                self.cropController = nil
            }
        }
    }

    private func finishAlbum(withImage image: UIImage? = nil, withVideo video: URL? = nil) {
        // All photo library image outputs are resized per the configuration before returning; the original image is kept when not configured
        let resizedImage = image?.resizedForTargetImageSize(configuration.targetImageSize)
        self.configuration.finishBlock?(resizedImage, video)
        self.dismissAlbum()
    }

    // MARK: Public
    public func presentPHPicker() {
        var pickerConfig = PHPickerConfiguration()
        if configuration.allowsVideo {
            pickerConfig.filter = .any(of: [.images, .videos])
        } else {
            pickerConfig.filter = .images
        }
        pickerConfig.selectionLimit = 1
        let picker = PHPickerViewController(configuration: pickerConfig)
        picker.delegate = self
        albumPicker = picker
        navigationController = UINavigationController(rootViewController: picker)
        navigationController?.modalPresentationStyle = .fullScreen
        guard let navigationController else { return }
        self.configuration.fromViewController?.present(navigationController, animated: true)
    }

    public func presentUIImagePicker() {
        let picker = UIImagePickerController()
        picker.delegate = self
        if configuration.allowsVideo {
            picker.mediaTypes = ["public.image", "public.movie"]
        } else {
            picker.mediaTypes = ["public.image"]
        }
        picker.sourceType = .photoLibrary
        picker.allowsEditing = false
        picker.modalPresentationStyle = .fullScreen
        self.configuration.fromViewController?.present(picker, animated: true, completion: nil)
    }
}

extension AlbumManager: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    public func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        if let image = info[.originalImage] as? UIImage {
            self.finishAlbum(withImage: image)
        }
        if let mediaURL = info[.mediaURL] as? URL {
            self.finishAlbum(withVideo: mediaURL)
        }
        picker.dismiss(animated: true)
    }
}

extension AlbumManager: PHPickerViewControllerDelegate {
    public func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        // Not select image
        if isEmptyArray(results) {
            finishAlbum()
            return
        }
        guard let itemProvider = results.first?.itemProvider else { return }
        if itemProvider.canLoadObject(ofClass: UIImage.self) {
            handleImageItem(picker, itemProvider: itemProvider)
        }
        if itemProvider.hasItemConformingToTypeIdentifier(UTType.movie.identifier) {
            handleVideoItem(picker, itemProvider: itemProvider)
        }
    }

    func handleImageItem(_ picker: PHPickerViewController, itemProvider: NSItemProvider) {
        if didEnterCrop {
            return
        }
        didEnterCrop = true
        itemProvider.loadObject(ofClass: UIImage.self) { [weak self] image, error in
            if let error {
                self?.didEnterCrop = false
                MSLogger.error("AlbumManager didFinishPicking error: \(error)")
                return
            }
            guard let self, let image = image as? UIImage else { return }
            DispatchQueue.main.async {
                // No need editing
                guard self.configuration.allowsEditing else {
                    self.finishAlbum(withImage: image)
                    return
                }
                self.showCropController(picker, image: image)
            }
        }
    }

    func handleVideoItem(_ picker: PHPickerViewController, itemProvider: NSItemProvider) {
        let loadingView = MSAlert.loadingToast(from: picker)
        loadingView.presentAlert()

        itemProvider.loadFileRepresentation(forTypeIdentifier: UTType.movie.identifier) { [weak self] url, error in
            DispatchQueue.asyncMain {
                loadingView.dismissAlert()
            }
            if let error = error {
                MSLogger.error("AlbumManager didFinishPicking video error: \(error)")
                return
            }
            guard let self, let url = url else { return }
            DispatchQueue.main.async {
                self.finishAlbum(withVideo: url)
            }
        }
    }

    func showCropController(_ picker: PHPickerViewController, image: UIImage) {
        let cropController = TOCropViewController(croppingStyle: .default, image: image)
        cropController.delegate =  self
        cropController.modalPresentationStyle = .fullScreen
        cropController.aspectRatioPickerButtonHidden = true
        cropController.resetAspectRatioEnabled = false
        cropController.aspectRatioLockEnabled = true
        cropController.setAspectRatioPreset(CGSize(width: 1, height: 1), animated: false)
        picker.navigationController?.pushViewController(cropController, animated: true)
    }
}

extension AlbumManager: TOCropViewControllerDelegate {
    public func cropViewController(_ cropViewController: TOCropViewController, didCropTo image: UIImage, with cropRect: CGRect, angle: Int) {
        didEnterCrop = false
        MSLogger.info("AlbumManager cropViewController didCropTo: \(image) cropRect: \(cropRect) angle: \(angle)")
        finishAlbum(withImage: image)
    }

    public func cropViewController(_ cropViewController: TOCropViewController, didFinishCancelled cancelled: Bool) {
        didEnterCrop = false
        MSLogger.info("AlbumManager cropViewController didFinishCancelled")
        navigationController?.popViewController(animated: true)
    }
}
