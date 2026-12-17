//
//  UIView+EmptyView.swift
//  MossClientUI
//

import Foundation
import ObjectiveC
import SnapKit
import UIKit
import MossKit

public extension UIView {
    enum EmptyImage {
        case defaultData
        case noData

        var image: UIImage? {
            switch self {
            case .defaultData:
                return UIImage.clientUI("app_empty_mosavi")
            case .noData:
                return UIImage.clientUI("empty_data")
            }
        }

        var size: CGSize {
            switch self {
            case .defaultData:
                return CGSize(width: 150.0, height: 150.0)
            case .noData:
                return CGSize(width: 200.0, height: 200.0)
            }
        }

        var centerYOffset: CGFloat {
            return -(size.height * 1.0 / 2.0)
        }
    }

    private static var key: UInt8 = 0
    private var emptyView: UIView? {
        get {
            return objc_getAssociatedObject(self, &Self.key) as? UIView
        }
        set {
            objc_setAssociatedObject(self, &Self.key, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    func addEmptyView(emptyImage: EmptyImage = .defaultData, emptyText: String? = nil) {
        if let emptyView {
            emptyView.removeFromSuperview()
            self.emptyView = nil
        }
        let view = UIView()
        self.addSubview(view)
        view.snp.makeConstraints { make in
            make.width.equalTo(emptyImage.size.width)
            make.height.equalTo(emptyImage.size.height)
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(emptyImage.centerYOffset)
        }
        let emptyImageView = emptyImageView(type: emptyImage)
        view.addSubview(emptyImageView)
        emptyImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        if let emptyText, emptyText.count > 0 {
            let textLabel = emptyLabel()
            textLabel.text = emptyText
            view.addSubview(textLabel)
            textLabel.snp.makeConstraints { make in
                make.top.equalTo(emptyImageView.snp.bottom).offset(12.0)
                make.width.equalToSuperview()
            }
        }
        self.emptyView = view
    }

    func removeEmptyView() {
        guard let emptyView else {
            return
        }
        emptyView.removeFromSuperview()
        self.emptyView = nil
    }

    func emptyLabel() -> UILabel {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = UIColor.clientUI("text-color-placeholder")!
        label.numberOfLines = 0
        label.textAlignment = .center
        label.lineBreakMode = .byWordWrapping
        return label
    }

    func emptyImageView(type: EmptyImage) -> UIImageView {
        return UIImageView(image: type.image)
    }
}
