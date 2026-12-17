//
//  VideoPreviewViewController+Action.swift
//  MossClientUI
//

import UIKit
import MossClientCore
import MossClientNet
import MossKit

extension VideoPreviewViewController {
    @objc func downloadButtonAction() {
        guard let videoItem = mediaData.value(of: pageIndex) else {
            return
        }
        if videoItem.localFileExists, let localPathURL = videoItem.localPathURL {
            // Save video if local video cache exist
            saveVideoToAlbum(cacheURL: localPathURL)
        } else if let videoURL = videoItem.videoPlayURL {
            // Otherwise download server video
            guard downloadView == nil else {
                return
            }
            let progressView = VideoCacheView()
            let controller = VideoCacheDownloadController()
            progressView.delegate = self
            downloadView = progressView
            downloadController = controller
            progressView.showInView(view: view)

            controller.startKTVCache(videoURL: videoURL) { [weak self] loadedLength, totalLength in
                self?.downloadView?.updateProgress(loadedLength: loadedLength, totalLength: totalLength)
            } completion: { [weak self] videoURL, cacheURL, error in
                self?.videoCacheCompltion(videoURL: videoURL, cacheURL: cacheURL, error: error)
            }
        }
    }

    private func closeDownloadView() {
        downloadController?.cancel()
        downloadController = nil
        downloadView?.removeFromSuperview()
        downloadView = nil
    }

    func saveVideoToAlbum(cacheURL: URL?) {
        if UIDevice.isMac, let url = cacheURL {
            url.saveToMac()
            return
        }
        // Save cache to album
        if let path = cacheURL?.path {
            UISaveVideoAtPathToSavedPhotosAlbum(path, self, #selector(handleVideoSave(_:didCompleteWithError:context:)), nil)
        }
    }

    @objc private func handleVideoSave(_ videoPath: String, didCompleteWithError error: Error?, context: UnsafeRawPointer) {
        closeDownloadView()
        if let error = error {
            MSAlert.showSaveFailedToast()
            MSLogger.error("Video save didCompleteWithError: \(error)")
        } else {
            MSAlert.showSaveSuccessToast()
            MSLogger.info("Video save didCompleteWithError success")
        }
    }
}

extension VideoPreviewViewController: VideoCacheViewDelegate {
    public func cacheViewDidClose() {
        closeDownloadView()
    }

    func videoCacheCompltion(videoURL: URL, cacheURL: URL?, error: Error?) {
        guard error == nil else {
            closeDownloadView()
            MSAlert.showNetworkErrorToast()
            return
        }
        guard let cacheURL else {
            closeDownloadView()
            MSAlert.showSaveFailedToast()
            return
        }
        saveVideoToAlbum(cacheURL: cacheURL)
    }
}
