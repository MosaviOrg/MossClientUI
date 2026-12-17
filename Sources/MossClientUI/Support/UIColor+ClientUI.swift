//
//  UIColor+ClientUI.swift
//  MossClientUI
//

import UIKit
import MossKit

public extension UIColor {
    /// Resolves to a static color based on the current host appearance, reading the latest appearance state on each access.
    /// After a theme change, re-read from the original dynamic color; an already resolved color does not update automatically.
    var resolvedAppearanceColor: UIColor {
        if ClientUIEnvironment.isDarkInterfaceStyleProvider() {
            return self.darkModeVariant
        } else {
            return self.lightModeVariant
        }
    }
}

extension UIColor {
    /// Reads a color from ClientUI's own resources and keeps the optional result, leaving unwrapping to the caller.
    static func clientUI(_ name: String) -> UIColor? {
        return UIColor(named: name, in: .module, compatibleWith: nil)
    }
}
