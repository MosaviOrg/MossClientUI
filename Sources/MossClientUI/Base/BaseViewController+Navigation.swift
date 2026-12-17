//
//  BaseViewController+Navigation.swift
//  MossClientUI
//

import UIKit

// MARK: - Navigation Items
public extension BaseViewController {
    func makeLeftNavigationItemView(_ arrangedSubviews: [UIView] = [], spacing: CGFloat = 8.0) -> UIStackView {
        makeNavigationItemView(arrangedSubviews, spacing: spacing)
    }

    func makeRightNavigationItemView(_ arrangedSubviews: [UIView] = [], spacing: CGFloat = 8.0) -> UIStackView {
        makeNavigationItemView(arrangedSubviews, spacing: spacing)
    }

    func makeLeftNavigationBarButtonItem(_ arrangedSubviews: [UIView], spacing: CGFloat = 8.0) -> UIBarButtonItem? {
        makeNavigationBarButtonItem(arrangedSubviews, spacing: spacing, isLeftItem: true)
    }

    func makeRightNavigationBarButtonItem(_ arrangedSubviews: [UIView], spacing: CGFloat = 8.0) -> UIBarButtonItem? {
        makeNavigationBarButtonItem(arrangedSubviews, spacing: spacing, isLeftItem: false)
    }

    func updateNavigationItemViewSize() {
        updateNavigationItemViewSize(navigationItem.leftBarButtonItem?.customView)
        updateNavigationItemViewSize(navigationItem.rightBarButtonItem?.customView)
        navigationItem.leftBarButtonItems?.forEach { updateNavigationItemViewSize($0.customView) }
        navigationItem.rightBarButtonItems?.forEach { updateNavigationItemViewSize($0.customView) }
    }

    private func updateNavigationItemViewSize(_ itemView: UIView?) {
        guard let itemView else { return }
        itemView.setNeedsLayout()
        let size = itemView.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
        itemView.frame = CGRect(origin: itemView.frame.origin, size: size)
        itemView.setNeedsLayout()
    }

    private func makeNavigationBarButtonItem(
        _ arrangedSubviews: [UIView],
        spacing: CGFloat,
        isLeftItem: Bool
    ) -> UIBarButtonItem? {
        guard arrangedSubviews.isEmpty == false else { return nil }
        let itemView: UIStackView
        if isLeftItem {
            itemView = makeLeftNavigationItemView(arrangedSubviews, spacing: spacing)
        } else {
            itemView = makeRightNavigationItemView(arrangedSubviews, spacing: spacing)
        }
        updateNavigationItemViewSize(itemView)
        return UIBarButtonItem(customView: itemView)
    }

    private func makeNavigationItemView(_ arrangedSubviews: [UIView], spacing: CGFloat) -> UIStackView {
        let stackView = UIStackView(arrangedSubviews: arrangedSubviews)
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = spacing
        return stackView
    }
}
