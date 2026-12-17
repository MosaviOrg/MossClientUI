//
//  PhotoBrowserVideoCell.swift
//  MossClientUI
//

import UIKit
import JXPhotoBrowser
import AVFoundation
import MossClientNet
import MossKit

final class PhotoBrowserVideoPlayerView: UIView {

    override static var layerClass: AnyClass {
        return AVPlayerLayer.self
    }

    var playerLayer: AVPlayerLayer {
        guard let playerLayer = layer as? AVPlayerLayer else {
            preconditionFailure("PhotoBrowserVideoPlayerView.layer must be AVPlayerLayer")
        }
        return playerLayer
    }

    init(player: AVPlayer) {
        super.init(frame: .zero)
        playerLayer.player = player
        playerLayer.videoGravity = .resizeAspect
        isUserInteractionEnabled = false
        clipsToBounds = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

public class PhotoBrowserVideoCell: JXPhotoBrowserImageCell {

    /// Bool indicates cell will dismiss or not
    public var cellPanChangeBlock: ((Bool) -> Void)?
    public var customLongPressAction: (() -> Void)?

    let gradientLayer = CAGradientLayer()

    var playerItemObservation: NSKeyValueObservation?
    var playbackLikelyObservation: NSKeyValueObservation?
    var timeControlStatusObservation: NSKeyValueObservation?
    var rateObserver: NSKeyValueObservation?
    var timeObserver: Any?
    var isScrubbing = false
    var isSeeking = false
    var isWaitingForPlaybackAfterSeek = false
    var wasPlayingBeforeScrub = false
    var seekGeneration = 0
    var isPanningVideo = false
    /// Holds the encrypted resource loader externally so it is not released before the AVAsset.
    var encryptedStreamingItem: EncryptedStreamingPlayerItem?

    public var videoSize: CGSize = .zero {
        didSet {
            setNeedsLayout()
        }
    }

    deinit {
        clearPlayerObservers()
        player.currentItem?.asset.cancelLoading()
        player.currentItem?.cancelPendingSeeks()
        player.cancelPendingPrerolls()
    }

    // MARK: Cell
    public override func constructSubviews() {
        super.constructSubviews()
        configureCellSubviews()
        buildConstraints()
        setupGradientLayer()
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        updateGradientLayerFrame()
    }

    public override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil else {
            return
        }
        // The progress bar's touch area is small and easily triggers paging by mistake, which hurts the user experience.
        // Control bar drags take priority over outer paging drags so content does not switch while using the progress bar.
        photoBrowser?.browserView.scrollView.panGestureRecognizer.require(toFail: controlBarPanGesture)
    }

    public override func onDoubleTap(_ tap: UITapGestureRecognizer) {
        // Disable double tap
        return
    }

    public override func onSingleTap(_ tap: UITapGestureRecognizer) {
        playOrPauseVideo(play: !isPlaying)
    }

    public override func onPan(_ pan: UIPanGestureRecognizer) {
        // The superclass gestures depend on imageView.image; use an empty image when there is no cover to keep the same gesture logic.
        if imageView.image == nil {
            imageView.image = UIImage()
            layoutIfNeeded()
        }
        super.onPan(pan)

        switch pan.state {
        case .began, .changed:
            setVideoControlsHiddenByPan(true)
        case .ended, .cancelled:
            let isDown = pan.velocity(in: self).y > 0
            if isDown {
                setVideoControlsHiddenByPan(true)
            } else {
                setVideoControlsHiddenByPan(false)
            }
        default:
            setVideoControlsHiddenByPan(false)
        }
    }

    public override func computeImageLayoutSize(for image: UIImage?, in scrollView: UIScrollView) -> CGSize {
        guard videoSize.width > 0, videoSize.height > 0 else {
            return super.computeImageLayoutSize(for: image, in: scrollView)
        }
        let scale = min(
            scrollView.bounds.width / videoSize.width,
            scrollView.bounds.height / videoSize.height
        )
        return CGSize(
            width: floor(videoSize.width * scale),
            height: floor(videoSize.height * scale)
        )
    }

    public func cellWillDisappear() {
        playOrPauseVideo(play: false)
    }

    // MARK: Subview
    lazy var player = AVPlayer()
    var playerLayer: AVPlayerLayer {
        return videoContainerView.playerLayer
    }

    lazy var videoContainerView = PhotoBrowserVideoPlayerView(player: player)

    lazy var playIcon: UIImageView = {
        let imageView = UIImageView(image: UIImage.clientUI("video_play_80"))
        return imageView
    }()

    lazy var closeButton: CustomButton = {
        let button = CustomButton()
        button.image = UIImage.clientUI("media_preview_close")
        button.hitTestEdgeInsets = .init(top: -10, left: -10, bottom: -10, right: -10)
        button.addTarget(self, action: #selector(closeButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var controlBar: UIView = {
        let view = UIView()
        return view
    }()

    lazy var controlBarPanGesture: UIPanGestureRecognizer = {
        let gesture = UIPanGestureRecognizer(target: self, action: #selector(controlBarPanAction(_:)))
        gesture.cancelsTouchesInView = false
        return gesture
    }()

    lazy var currentTimeLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.clientUI("White_100")!
        label.font = .pingFangSemibold(ofSize: .bodyMedium)
        label.text = 0.0.formattedDurationString
        return label
    }()

    lazy var durationLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.clientUI("White_55")!
        label.font = .pingFangSemibold(ofSize: .bodyMedium)
        label.text = 0.0.formattedDurationString
        return label
    }()

    lazy var slider: UISlider = {
        let slider = UISlider()
        slider.minimumValue = 0
        slider.minimumTrackTintColor = UIColor.clientUI("White_100")!
        slider.maximumTrackTintColor = UIColor.clientUI("White_35")!
        let thumbImage = UIImage.circularImage(with: UIColor.clientUI("White_100")!, size: .init(width: 10, height: 10))
        slider.setThumbImage(thumbImage, for: .normal)
        slider.hitTestEdgeInsets = .init(top: -8, left: -8, bottom: -8, right: -8)
        slider.addTarget(self, action: #selector(sliderTouchDown(_:)), for: .touchDown)
        slider.addTarget(self, action: #selector(sliderValueChanged(_:)), for: .valueChanged)
        slider.addTarget(self, action: #selector(sliderTouchEnded(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        return slider
    }()
}
