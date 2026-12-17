//
//  PhotoBrowserVideoCell+Layout.swift
//  MossClientUI
//

import UIKit
import AVFoundation
import SnapKit
import MossKit

extension PhotoBrowserVideoCell {

    // MARK: Layout
    func configureCellSubviews() {
        setupLongPress()
        imageView.addSubview(videoContainerView)
        videoContainerView.frame = imageView.bounds
        videoContainerView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(playIcon)
        addSubview(closeButton)
        addSubview(controlBar)
        controlBar.addGestureRecognizer(controlBarPanGesture)
        controlBar.addSubview(slider)
        controlBar.addSubview(currentTimeLabel)
        controlBar.addSubview(durationLabel)
    }

    func setupGradientLayer() {
        gradientLayer.colors = [
            UIColor.black.withAlphaComponent(0.8).cgColor,
            UIColor.black.withAlphaComponent(0.0).cgColor
        ]

        gradientLayer.startPoint = CGPoint(x: 0.5, y: 1.0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 0.0)
        gradientLayer.locations = [0, 1]
        layer.insertSublayer(gradientLayer, below: playIcon.layer)
    }

    func updateGradientLayerFrame() {
        let layerHeight = SAFE_AREA_INSETS.bottom + 150
        let layerY = height - layerHeight
        gradientLayer.frame = .init(x: 0, y: layerY, width: width, height: layerHeight)
    }

    func buildConstraints() {
        playIcon.snp.makeConstraints { make in
            make.width.height.equalTo(80.0)
            make.center.equalToSuperview()
        }
        closeButton.snp.makeConstraints { make in
            make.width.height.equalTo(28.0)
            make.left.equalToSuperview().offset(16.0)
            make.top.equalTo(controlBar.snp.bottom).offset(20.0)
        }
        controlBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview().inset(SAFE_AREA_INSETS.bottom + 60.0)
            make.height.equalTo(36.0)
        }
        slider.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(20.0)
            make.right.equalToSuperview().inset(20.0)
            make.height.equalTo(16.0)
            make.bottom.equalToSuperview()
        }
        currentTimeLabel.snp.makeConstraints { make in
            make.left.equalTo(slider)
            make.bottom.equalTo(slider.snp.top).offset(-2)
        }
        durationLabel.snp.makeConstraints { make in
            make.left.equalTo(currentTimeLabel.snp.right)
            make.bottom.equalTo(currentTimeLabel)
        }
    }

    func setupLongPress() {
        longPressedAction = { [weak self] _, _ in
            guard let self else { return }
            customLongPressAction?()
        }
    }

    func setVideoControlsHiddenByPan(_ isHidden: Bool) {
        isPanningVideo = isHidden
        cellPanChangeBlock?(isHidden)
        closeButton.isHidden = isHidden
        controlBar.isHidden = isHidden
        gradientLayer.isHidden = isHidden
        playIcon.isHidden = isHidden || isPlaying
    }
}
