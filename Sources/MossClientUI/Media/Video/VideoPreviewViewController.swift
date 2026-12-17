//
//  VideoPreviewViewController.swift
//  MossClientUI
//

import UIKit
import MossClientCore
import MossClientNet
import JXPhotoBrowser
import MossKit
import SDWebImage
import SnapKit

public class VideoPreviewViewController: MSPhotoBrowser {

    public var mediaData: [VideoPreviewItem] = []
    public let initIndex: Int
    public var silentPlay: Bool = false
    public init(initIndex: Int, mediaData: [VideoPreviewItem], silentPlay: Bool = false) {
        self.initIndex = initIndex
        self.mediaData = mediaData
        self.silentPlay = silentPlay
        super.init()
        setupBrowser()
        pageIndex = initIndex
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        // Image memory release
        SDImageCache.shared.clearMemory()
        MSLogger.info("VideoPreviewViewController deinit")
    }

    public override func viewDidLoad() {
        setupSubviews()
        updateUI()
        super.viewDidLoad()
        self.playInitVideo()
    }

    private func playInitVideo() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            guard let self else { return }
            if let videoCell = currentCell as? PhotoBrowserVideoCell {
                videoCell.playOrPauseVideo(play: true)
            }
        }
    }

    // MARK: - Browser

    weak private(set) var currentCell: JXPhotoBrowserCell?
    private func setupBrowser() {
        numberOfItems = { [weak self] in
            guard let self else {
                return 0
            }
            return mediaData.count
        }
        cellClassAtIndex = { [weak self] index in
            guard let self else {
                return JXPhotoBrowserImageCell.self
            }
            return cellClassAtIndex(index: index)
        }
        reloadCellAtIndex = { [weak self] context in
            guard let self else {
                return
            }
            reloadCellAtIndex(context: context)
        }
        cellWillDisappear = { [weak self] cell, index in
            self?.mediaCellWillDisappear(cell: cell, index: index)
        }
        cellWillAppear = { [weak self] cell, _ in
            self?.currentCell = cell
        }
        cellDidAppear = { [weak self] cell, index in
            self?.mediaCellDidAppear(cell: cell, index: index)
        }
    }

    private func cellClassAtIndex(index: Int) -> JXPhotoBrowserImageCell.Type {
        return PhotoBrowserVideoCell.self
    }

    private func reloadCellAtIndex(context: ReloadCellContext) {
        if let item = mediaData.value(of: context.index),
           let videoCell = context.cell as? PhotoBrowserVideoCell {
            reloadVideoCell(cell: videoCell, item: item)
            videoCell.cellPanChangeBlock = { [weak self] dismiss in
                self?.updateButtonStatus(isHidden: dismiss)
            }
        }
    }

    private func reloadVideoCell(cell: PhotoBrowserVideoCell, item: VideoPreviewItem) {
        if let previewURL = item.previewCoverURL {
            let placeholderImage = item.previewPlaceholder
            cell.imageView.sd_setImage(with: previewURL, placeholderImage: placeholderImage)
        } else {
            // local cover cache did not exist
            // Must set a empty image for ImageCell pan dismiss cell
            cell.imageView.image = UIImage()
        }
        cell.updateVideo(localVideoPathURL: item.localPathURL,
                         videoURL: item.videoPlayURL,
                         silentPlay: silentPlay)
        cell.videoSize = item.videoSize
    }

    private func mediaCellWillDisappear(cell: JXPhotoBrowserCell, index: Int) {
        if let videoCell = cell as? PhotoBrowserVideoCell {
            videoCell.cellWillDisappear()
        }
    }

    private func mediaCellDidAppear(cell: JXPhotoBrowserCell?, index: Int) {}

    // MARK: - UI

    private func setupSubviews() {
        browserView.addSubview(downloadButton)
    }

    private func updateButtonStatus(isHidden: Bool) {
        downloadButton.isHidden = isHidden
    }

    private func updateUI() {
        let bottomPadding = SAFE_AREA_INSETS.bottom + 12.0
        let originalHeight = 28.0
        downloadButton.snp.remakeConstraints { make in
            make.width.height.equalTo(originalHeight)
            make.bottom.equalToSuperview().inset(bottomPadding)
            make.right.equalToSuperview().inset(16.0)
        }
    }

    // MARK: - Subview

    var downloadView: VideoCacheView?
    var downloadController: VideoCacheDownloadController?

    lazy var downloadButton: CustomButton = {
        let button = CustomButton()
        button.image = UIImage.clientUI("media_preview_download")
        button.addTarget(self, action: #selector(downloadButtonAction), for: .touchUpInside)
        return button
    }()
}
