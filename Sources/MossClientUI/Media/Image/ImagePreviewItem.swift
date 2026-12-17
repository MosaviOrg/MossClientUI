//
//  ImagePreviewItem.swift
//  MossClientUI
//

import UIKit

public protocol ImagePreviewItem {
    /// original image local exists or not
    var originalImageExist: Bool { get }
    var previewURL: URL? { get }
    var previewPlaceholder: UIImage? { get }

    var fullImageURL: URL? { get }
    var fullImageCacheExists: Bool { get }

    var saveImageCachePath: String? { get }
}
