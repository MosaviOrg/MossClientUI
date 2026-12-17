//
//  MSPhotoBrowser.swift
//  MossClientUI
//

import UIKit
import JXPhotoBrowser

open class MSPhotoBrowser: JXPhotoBrowser {

    // MARK: - Keyboard Support

    open override var canBecomeFirstResponder: Bool {
        return true
    }

    open override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        guard let key = presses.first?.key else {
            super.pressesBegan(presses, with: event)
            return
        }

        // Exit on ESC from the Mac keyboard
        if key.keyCode == .keyboardEscape {
            self.dismiss()
            return
        }

        super.pressesBegan(presses, with: event)
    }
}
