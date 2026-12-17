//
//  URL+MacSaving.swift
//  MossClientUI
//

import Foundation
import MossClientCore
import UIKit
import MossKit

// Keep the original temporary directory; images and media files continue to share the same location.
let macMediaSavingDirectoryName = "MacTool"

public extension URL {
    /// Exports a local image or video file through the system share sheet on Mac.
    func saveToMac() {
        let fileManager = FileManager.default
        let tempDirectory = fileManager.temporaryDirectory
        let filePreviewDirectory = tempDirectory.appendingPathComponent(macMediaSavingDirectoryName)
        try? fileManager.createDirectory(at: filePreviewDirectory, withIntermediateDirectories: true)

        let fileName = lastPathComponent
        let destinationURL = filePreviewDirectory.appendingPathComponent(fileName)

        do {
            if fileManager.fileExists(atPath: destinationURL.path) {
                try fileManager.removeItem(at: destinationURL)
            }
            // create a link to file
            try fileManager.linkItem(at: self, to: destinationURL)
        } catch {
            MSLogger.error("MacTool failed to create file link: \(error)")
            return
        }

        let activityViewController = UIActivityViewController(activityItems: [destinationURL], applicationActivities: nil)
        let topVC = Responder.topViewController
        topVC?.present(activityViewController, animated: true, completion: nil)
    }
}
