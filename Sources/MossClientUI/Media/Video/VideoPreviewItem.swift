//
//  VideoPreviewItem.swift
//  MossClientUI
//

import UIKit

public protocol VideoPreviewItem {
    var previewCoverURL: URL? { get }
    var previewPlaceholder: UIImage? { get }

    var localFileExists: Bool { get }
    var localPathURL: URL? { get }
    var videoPlayURL: URL? { get }
    var videoSize: CGSize { get }
}
