//
//  UIImage+PhotoSaving.swift
//  MossClientUI
//

import UIKit
import MossClientCore
import Foundation
import Photos
import MossKit

public extension UIImage {
    typealias SaveImageCompletion = (Bool, Error?) -> Void

    /// Save image to album, only can save PNG
    /// - Parameters:
    ///   - image: UIImage
    static func saveImageToPhotosAlbum(
        image: UIImage,
        completion: @escaping SaveImageCompletion
    ) {
        if UIDevice.isMac {
            saveImageToMac(image: image)
            return
        }
        PHPhotoLibrary.requestAuthorization { status in
            guard status == .authorized else {
                DispatchQueue.main.async {
                    completion(false, nil)
                }
                return
            }

            PHPhotoLibrary.shared().performChanges {
                let creationRequest = PHAssetCreationRequest.forAsset()
                if let imageData = image.pngData() {
                    creationRequest.addResource(with: .photo, data: imageData, options: nil)
                }
            } completionHandler: { success, error in
                DispatchQueue.main.async {
                    completion(success, error)
                }
            }
        }
    }

    /// Save local sandbox image path to album
    /// - Parameters:
    ///   - imageFilePath: Sandbox image path
    static func saveLocalImageToPhotosAlbum(
        imageFilePath: String,
        completion: @escaping SaveImageCompletion
    ) {
        guard FileManager.default.fileExists(atPath: imageFilePath) else {
            DispatchQueue.main.async {
                completion(false, nil)
            }
            return
        }
        if UIDevice.isMac {
            let url = URL(fileURLWithPath: imageFilePath)
            url.saveToMac()
            return
        }
        PHPhotoLibrary.requestAuthorization { status in
            guard status == .authorized || status == .limited else {
                DispatchQueue.main.async {
                    completion(false, nil)
                }
                return
            }

            let fileURL = URL(fileURLWithPath: imageFilePath)

            PHPhotoLibrary.shared().performChanges {
                let options = PHAssetResourceCreationOptions()
                let creationRequest = PHAssetCreationRequest.forAsset()
                creationRequest.addResource(with: .photo, fileURL: fileURL, options: options)
            } completionHandler: { success, error in
                DispatchQueue.main.async {
                    completion(success, error)
                }
            }
        }
    }
}

// MARK: - Mac Saving

private extension UIImage {
    static func saveImageToMac(image: UIImage) {
        let fileManager = FileManager.default
        let tempDirectory = fileManager.temporaryDirectory
        let filePreviewDirectory = tempDirectory.appendingPathComponent(macMediaSavingDirectoryName)
        try? fileManager.createDirectory(at: filePreviewDirectory, withIntermediateDirectories: true)

        let destinationURL = filePreviewDirectory.appendingPathComponent("image.png")

        do {
            if fileManager.fileExists(atPath: destinationURL.path) {
                try fileManager.removeItem(at: destinationURL)
            }
            // Save the image as a PNG file
            if let pngData = image.pngData() {
                try pngData.write(to: destinationURL)
            }
        } catch {
            MSLogger.error("MacTool failed to save image: \(error)")
            return
        }

        let activityViewController = UIActivityViewController(activityItems: [destinationURL], applicationActivities: nil)
        let topVC = Responder.topViewController
        topVC?.present(activityViewController, animated: true, completion: nil)
    }
}
