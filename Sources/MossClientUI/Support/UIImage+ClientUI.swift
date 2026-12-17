//
//  UIImage+ClientUI.swift
//  MossClientUI
//

import UIKit

extension UIImage {
    /// Reads an image from ClientUI's own resources and keeps the optional result, leaving unwrapping to the caller.
    static func clientUI(_ name: String) -> UIImage? {
        return UIImage(named: name, in: .module, compatibleWith: nil)
    }
}
