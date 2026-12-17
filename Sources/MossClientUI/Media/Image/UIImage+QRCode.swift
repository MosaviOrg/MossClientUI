//
//  UIImage+QRCode.swift
//  MossClientUI
//

import UIKit
import MossClientCore
import Vision

public extension UIImage {
    /// Checks whether the image contains a QR code
    func containsQRCode() -> Bool {
        guard let cgImage = self.cgImage else { return false }

        let request = VNDetectBarcodesRequest()
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

        do {
            try handler.perform([request])
            if let results = request.results {
                // Look for a QR code
                return results.contains(where: { $0.symbology == .qr })
            }
        } catch {
            MSLogger.error("Failed to perform QR code detection: \(error)")
        }

        return false
    }

    /// Gets the QR code content in the image
    func qrCodeContent() -> String? {
        guard let cgImage = self.cgImage else { return nil }

        let request = VNDetectBarcodesRequest()
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

        do {
            try handler.perform([request])
            if let results = request.results {
                // Get the QR code content
                for result in results where result.symbology == .qr {
                    return result.payloadStringValue
                }
            }
        } catch {
            MSLogger.error("Failed to perform QR code detection: \(error)")
        }

        return nil
    }
}
