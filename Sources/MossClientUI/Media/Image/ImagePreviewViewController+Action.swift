//
//  ImagePreviewViewController+Action.swift
//  MossClientUI
//

import UIKit
import MossClientCore
import MossClientNet
import MossKit

extension ImagePreviewViewController {
    @objc func downloadButtonAction() {
        guard let item = mediaData.value(of: pageIndex),
              let path = item.saveImageCachePath else {
            return
        }
        saveImageToAlbum(imagePath: path)
    }

    @objc func originalButtonAction() {
        guard let item = mediaData.value(of: pageIndex) else {
            return
        }
        if item.fullImageCacheExists {
            reloadData()
        } else {
            guard NetworkTool.isReachability(showToast: true) else {
                return
            }
            originalAlert = MSAlert(with: .loadingConfig.setFrom(self).setTitle(String.clientUI("universal_loading")).setTapToDismiss(true))
            originalAlert?.presentAlert()
            let imageURL = item.fullImageURL
            ImageTool.loadWebImage(imageUrl: imageURL) { [weak self] _, error, finished, url in
                guard let self else { return }
                self.originalAlert?.dismissAlert()
                guard imageURL == url else {
                    return
                }
                if error == nil && finished {
                    self.reloadData()
                    self.reloadButton()
                } else {
                    MSAlert.showNetworkErrorToast()
                    MSLogger.error("ImagePreview download original image error: \(String(describing: error))")
                }
            }
        }
    }

    func saveImageToAlbum(imagePath: String) {
        let topVC = Responder.topViewController
        UIImage.saveLocalImageToPhotosAlbum(imageFilePath: imagePath) { succeed, error in
            if succeed == false || error != nil {
                MSAlert.showSaveFailedToast(from: topVC)
                MSLogger.error("ImagePreview save image error: \(String(describing: error))")
            } else {
                MSAlert.showSaveSuccessToast(from: topVC)
            }
        }
    }

    func saveImageToAlbum(image: UIImage) {
        let topVC = Responder.topViewController
        UIImage.saveImageToPhotosAlbum(image: image) { succeed, error in
            if succeed == false || error != nil {
                MSAlert.showSaveFailedToast(from: topVC)
                MSLogger.error("ImagePreview save image error: \(String(describing: error))")
            } else {
                MSAlert.showSaveSuccessToast(from: topVC)
            }
        }
    }
}
