//
//  MossFWMenu.swift
//  MossClientUI
//

import UIKit
import FWPopupView
import MossKit
import NXNavigationExtension

public struct MossFWMenuItem {
    public let title: String
    public let icon: UIImage
    public let action: () -> Void

    public init(title: String, icon: UIImage, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }
}

public class MossFWMenu {
    public static let shared = MossFWMenu()

    weak var viewController: UIViewController?
    var menuView: FWMenuView?

    public func showMenu(in viewController: UIViewController,
                  items: [MossFWMenuItem]) {
        guard menuView == nil else {
            hide()
            return
        }

        self.viewController = viewController
        let titles: [String] = items.map { $0.title }
        let images: [UIImage] = items.map { $0.icon }
        let menuView = FWMenuView.menu(
            itemTitles: titles,
            itemImageNames: images,
            itemBlock: { [weak self] _, index, _ in
                let item = items[index]
                item.action()
                self?.hide()
            },
            property: self.menuProperty
        )
        menuView.attachedView = viewController.view
        menuView.show()
        self.menuView = menuView
    }

    public func hide() {
        self.menuView?.hide()
        self.menuView = nil
        self.viewController = nil
    }

    var menuProperty: FWMenuViewProperty {
        let property = FWMenuViewProperty()
        property.popupCustomAlignment = .topRight
        property.popupAnimationType = .scale
        property.maskViewColor = .clear
        property.touchWildToHide = "1"
        var top = 0.0
        if let nx_navigationBar = viewController?.nx_navigationBar {
            top = nx_navigationBar.height
        } else {
            top = NAVI_BAR_HEIGHT + SAFE_AREA_INSETS.top
        }
        property.popupViewEdgeInsets = .init(top: top, left: 0, bottom: 0, right: 16.0)
        property.topBottomMargin = 6.0
        property.letfRigthMargin = 16.0
        property.commponentMargin = 8.0
        property.animationDuration = 0.0
        property.popupArrowVertexScaleX = 0.95
        property.popupArrowStyle = .none
        property.backgroundColor = UIColor.clientUI("Gray10")!
        property.separatorColor = UIColor.clientUI("Gray4")!
        property.cornerRadius = 10.0
        property.titleTextAttributes = [
            .foregroundColor: UIColor.clientUI("White_100")!,
            .backgroundColor: UIColor.clear,
            .font: UIFont.pingFangSemibold(ofSize: .titleSmall)
        ]
        property.textAlignment = .left
        property.separatorInset = .init(top: 0, left: 44, bottom: 0, right: 16)
        return property
    }
}
