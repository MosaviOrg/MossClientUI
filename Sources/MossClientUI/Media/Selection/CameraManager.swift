//
//  CameraManager.swift
//  MossClientUI
//

import UIKit
import MossClientCore
import TOCropViewController
import MossKit

public struct CameraManagerConfiguration {
    public typealias CameraManagerConfigurationFinishBlock = ((UIImage?) -> Void)

    public var fromViewController: UIViewController?
    public var allowsEditing: Bool = false
    /// Target pixel size before returning images; nil means no resize
    public var targetImageSize: CGSize?
    public var finishBlock: CameraManagerConfigurationFinishBlock?

    public init(
        fromViewController: UIViewController? = nil,
        allowsEditing: Bool = false,
        targetImageSize: CGSize? = nil,
        finishBlock: CameraManagerConfigurationFinishBlock? = nil
    ) {
        self.fromViewController = fromViewController
        self.allowsEditing = allowsEditing
        self.targetImageSize = targetImageSize
        self.finishBlock = finishBlock
    }

    public static func `default`() -> Self {
        var configuration = CameraManagerConfiguration()
        configuration.fromViewController = Responder.topViewController
        return configuration
    }
}

public class CameraManager: NSObject {

    // MARK: Init
    public static func `default`(configuration: CameraManagerConfiguration? = nil) -> Self {
        if let configuration {
            let manager = Self.init(with: configuration)
            return manager
        }
        return Self.init(with: CameraManagerConfiguration.default())
    }

    private let configuration: CameraManagerConfiguration
    public required init(with configuration: CameraManagerConfiguration) {
        self.configuration = configuration
    }

    private var cameraImagePicker: UIImagePickerController?
    private var cropController: TOCropViewController?

    private func dismissCamera(animeted: Bool = true) {
        if let cameraImagePicker {
            cameraImagePicker.dismiss(animated: animeted)
            self.cameraImagePicker = nil
        }
    }

    private func finishCamera(with image: UIImage? = nil) {
        // All camera image outputs are resized per the configuration before returning; the original image is kept when not configured
        let resizedImage = image?.resizedForTargetImageSize(configuration.targetImageSize)
        self.configuration.finishBlock?(resizedImage)
        self.dismissCamera()
    }

    // MARK: Public
    public func presentCamera() {
        MediaAuthManager.checkCameraPermission { [weak self] isGranted in
            guard let self else { return }
            guard isGranted else { return }
            self.dismissCamera(animeted: false)
            let imagePicker = UIImagePickerController()
            imagePicker.modalPresentationStyle = .fullScreen
            imagePicker.sourceType = .camera
            imagePicker.allowsEditing = false
            imagePicker.delegate = self
            cameraImagePicker = imagePicker
            configuration.fromViewController?.present(imagePicker, animated: true)
        }
    }
}

extension CameraManager: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    public func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        guard let image = (info[UIImagePickerController.InfoKey.originalImage] as? UIImage) else { return }
        // No need editing
        guard configuration.allowsEditing else {
            finishCamera(with: image)
            return
        }
        guard let fromViewController = configuration.fromViewController else {
            return
        }
        if let cropController {
            cropController.dismiss(animated: false)
        }
        // Need editing
        let cropController = TOCropViewController(image: image)
        cropController.delegate = self
        cropController.modalPresentationStyle = .fullScreen
        cropController.resetAspectRatioEnabled = false
        cropController.aspectRatioPickerButtonHidden = true
        cropController.setAspectRatioPreset(CGSize(width: 1, height: 1), animated: false)
        self.cropController = cropController
        picker.dismiss(animated: true, completion: {
            cropController.presentAnimatedFrom(fromViewController, view: nil, frame: .zero, setup: nil, completion: nil)
        })
    }

    public func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        finishCamera()
    }
}

extension CameraManager: TOCropViewControllerDelegate {
    public func cropViewController(_ cropViewController: TOCropViewController, didCropTo image: UIImage, with cropRect: CGRect, angle: Int) {
        MSLogger.info("CameraManager cropViewController didCropTo: \(image) cropRect: \(cropRect) angle: \(angle)")
        cropViewController.dismiss(animated: false)
        finishCamera(with: image)
    }

    public func cropViewController(_ cropViewController: TOCropViewController, didFinishCancelled cancelled: Bool) {
        MSLogger.info("CameraManager cropViewController didFinishCancelled")
        finishCamera()
    }
}
