//
//  ImagePreviewViewController.swift
//  MossClientUI
//

import UIKit
import MossClientCore
import MossKit
import SnapKit
import JXPhotoBrowser
import SDWebImage

public class ImagePreviewViewController: MSPhotoBrowser {

    public var mediaData: [ImagePreviewItem] = []
    public let initIndex: Int
    public init(initIndex: Int, mediaData: [ImagePreviewItem]) {
        self.initIndex = initIndex
        self.mediaData = mediaData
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
        MSLogger.info("ImagePreviewViewController deinit")
    }

    public override func viewDidLoad() {
        setupSubviews()
        updateUI()
        super.viewDidLoad()
    }

    // MARK: - Browser

    /// Keeps the existing image loading configuration, then attaches the default menu to each image cell.
    public func setupDefaultPreviewMenu(handleQRCodeContent: ((String) -> Void)? = nil) {
        let reloadCell = reloadCellAtIndex
        reloadCellAtIndex = { context in
            reloadCell(context)
            if let imageCell = context.cell as? PhotoBrowserImageCell {
                imageCell.setupDefaultPreviewMenu(handleQRCodeContent: handleQRCodeContent)
            }
        }
    }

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
        cellDidAppear = { [weak self] cell, index in
            self?.mediaCellDidAppear(cell: cell, index: index)
        }
    }

    private func cellClassAtIndex(index: Int) -> JXPhotoBrowserImageCell.Type {
        return PhotoBrowserImageCell.self
    }

    private func reloadCellAtIndex(context: ReloadCellContext) {
        if let item = mediaData.value(of: context.index),
           let imageCell = context.cell as? PhotoBrowserImageCell {
            reloadImageCell(cell: imageCell, item: item)
            imageCell.cellPanChangeBlock = { [weak self] dismiss in
                self?.updateButtonStatus(isHidden: dismiss)
            }
        }
    }

    private func reloadImageCell(cell: PhotoBrowserImageCell, item: ImagePreviewItem) {
        let previewURL = item.previewURL
        let placeholderImage = item.previewPlaceholder
        cell.imageView.sd_setImage(with: previewURL, placeholderImage: placeholderImage)
    }

    private func mediaCellDidAppear(cell: JXPhotoBrowserCell?, index: Int) {
        reloadButton(index: index)
    }

    // MARK: - UI

    private func setupSubviews() {
        browserView.addSubview(downloadButton)
        browserView.addSubview(originalButton)
        reloadButton(index: initIndex)
    }

    func reloadButton(index: Int? = nil) {
        let currIndex = index ?? pageIndex
        guard let model = mediaData.value(of: currIndex) else {
            return
        }
        showOriginal = !model.originalImageExist
    }

    var showOriginal: Bool = false {
        didSet {
            updateUI()
        }
    }

    private func updateButtonStatus(isHidden: Bool) {
        downloadButton.isHidden = isHidden
        originalButton.isHidden = showOriginal ? isHidden : true
    }

    private func updateUI() {
        let bottomPadding = SAFE_AREA_INSETS.bottom + 12.0
        let originalHeight = 28.0
        if showOriginal {
            originalButton.isHidden = false
            originalButton.snp.remakeConstraints { make in
                make.bottom.equalToSuperview().inset(bottomPadding)
                make.right.equalToSuperview().inset(16.0)
            }
            downloadButton.snp.remakeConstraints { make in
                make.width.height.equalTo(originalHeight)
                make.right.equalTo(originalButton.snp.left).offset(-6)
                make.centerY.equalTo(originalButton)
            }
        } else {
            originalButton.isHidden = true
            downloadButton.snp.remakeConstraints { make in
                make.width.height.equalTo(originalHeight)
                make.bottom.equalToSuperview().inset(bottomPadding)
                make.right.equalToSuperview().inset(16.0)
            }
        }
    }

    // MARK: - Subview

    var originalAlert: MSAlert?

    lazy var downloadButton: CustomButton = {
        let button = CustomButton()
        button.image = UIImage.clientUI("media_preview_download")
        button.addTarget(self, action: #selector(downloadButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var originalButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.contentInsets = .init(top: 0, leading: 2, bottom: 0, trailing: 4)
        config.imagePlacement = .leading
        config.imagePadding = 2.0
        config.image = UIImage.clientUI("media_preview_original_image")
        let attributes = AttributeContainer([
            .font: UIFont.pingFangRegular(ofSize: .titleMedium),
            .foregroundColor: UIColor.clientUI("Brand7")!
        ])
        config.attributedTitle = AttributedString(String.clientUI("image_preview_full_photo"), attributes: attributes)
        let button = UIButton(configuration: config)
        button.backgroundColor = UIColor.clientUI("Black_50")!
        button.layer.cornerRadius = 4.0
        button.addTarget(self, action: #selector(originalButtonAction), for: .touchUpInside)
        return button
    }()
}
