//
//  PhotoBrowserVideoCell+Playback.swift
//  MossClientUI
//

import UIKit
import MossClientCore
import AVFoundation
import MossClientNet
import MossKit

extension PhotoBrowserVideoCell {

    // MARK: Video
    public var isPlaying: Bool {
        return player.rate != 0 ||
            isWaitingForPlaybackAfterSeek ||
            player.timeControlStatus == .waitingToPlayAtSpecifiedRate
    }

    /// Supports local files, plain remote URLs, business-signed remote URLs and encrypted streaming resource contexts.
    public func updateVideo(
        localVideoPathURL: URL?,
        videoURL: URL?,
        streamingItem: EncryptedStreamingPlayerItem? = nil,
        silentPlay: Bool = false
    ) {
        imageView.isHidden = false
        videoContainerView.isHidden = true
        if let streamingItem,
           encryptedStreamingItem === streamingItem,
           player.currentItem != nil {
            videoContainerView.isHidden = false
            updateVolume(silentPlay: silentPlay)
            return
        }

        clearPlayerObservers()
        resetScrubbingState()
        detachEncryptedStreamingItemIfNeeded()

        if let streamingItem {
            encryptedStreamingItem = streamingItem
            let playerItem = streamingItem.makePlayerItem()
            player.replaceCurrentItem(with: playerItem)
            setupPlayer()
        } else if let localVideoPathURL,
                  FileManager.default.fileExists(atPath: localVideoPathURL.path) {
            let item = AVPlayerItem(url: localVideoPathURL)
            player.replaceCurrentItem(with: item)
            setupPlayer()
        } else if let videoURL {
            let item = VideoTool.signedPlayerItem(url: videoURL)
            player.replaceCurrentItem(with: item)
            setupPlayer()
        } else {
            // Clear the old player item when no resource is available so a reused cell does not keep playing the old video.
            player.replaceCurrentItem(with: nil)
            videoContainerView.isHidden = true
        }
        updateVolume(silentPlay: silentPlay)
    }

    public func playOrPauseVideo(play: Bool) {
        if play {
            // Configure AVAudioSession
            setupAudioSession()

            if let currentItem = player.currentItem,
               CMTimeGetSeconds(currentItem.currentTime()) >= CMTimeGetSeconds(currentItem.duration) {
                player.seek(to: .zero) { [weak self] _ in
                    self?.player.play()
                }
            } else {
                player.play()
            }
            playIcon.isHidden = true
        } else {
            isWaitingForPlaybackAfterSeek = false
            wasPlayingBeforeScrub = false
            player.pause()
            playIcon.isHidden = isPanningVideo
        }
    }

    func clearPlayerObservers() {
        if let observer = timeObserver {
            player.removeTimeObserver(observer)
            timeObserver = nil
        }
        playerItemObservation?.invalidate()
        playerItemObservation = nil
        playbackLikelyObservation?.invalidate()
        playbackLikelyObservation = nil
        timeControlStatusObservation?.invalidate()
        timeControlStatusObservation = nil
        rateObserver?.invalidate()
        rateObserver = nil
    }

    func resetScrubbingState() {
        isScrubbing = false
        isSeeking = false
        isWaitingForPlaybackAfterSeek = false
        wasPlayingBeforeScrub = false
        seekGeneration += 1
    }

    private func detachEncryptedStreamingItemIfNeeded() {
        guard encryptedStreamingItem != nil else {
            return
        }
        // Unbind the old encrypted player item when the cell switches playback resources.
        player.replaceCurrentItem(with: nil)
        encryptedStreamingItem = nil
    }

    func updateVolume(silentPlay: Bool) {
        player.volume = silentPlay ? 0 : 1
    }

    func setupAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .moviePlayback, options: [])
            try session.setActive(true)
        } catch {
            MSLogger.error("PhotoBrowserVideoCell Failed to set up AVAudioSession: \(error)")
        }
    }

    func setupPlayer() {
        // Use a periodic callback to sync the progress UI.
        timeObserver = player.addPeriodicTimeObserver(forInterval: CMTime(seconds: 1, preferredTimescale: 600), queue: .main) { [weak self] time in
            guard let self = self else { return }
            let currentTime = CMTimeGetSeconds(time)
            let duration = CMTimeGetSeconds(self.player.currentItem?.duration ?? CMTime.zero)
            // While dragging, seeking or waiting for the target position to buffer, the user-selected position takes precedence.
            if self.isScrubbing == false,
               self.isSeeking == false,
               self.isWaitingForPlaybackAfterSeek == false {
                self.updateCurrentTimeUI(seconds: currentTime, syncSlider: true)
            }
            if duration.isNormal {
                self.durationLabel.text = " / " + duration.formattedDurationString
            }
        }
        // Observe the player status with block-based KVO.
        playerItemObservation = player.currentItem?.observe(\.status, options: [.new, .initial]) { [weak self] playerItem, _ in
            guard let self = self else { return }
            switch playerItem.status {
            case .readyToPlay:
                self.controlBar.isHidden = self.isPanningVideo
                self.videoContainerView.isHidden = false
                // Load the video duration
                let duration = CMTimeGetSeconds(playerItem.duration)
                self.slider.maximumValue = Float(duration)
                self.durationLabel.text = " / " + duration.formattedDurationString
                self.observePlaybackLikelyToKeepUp(playerItem)
            case .failed:
                if let error = playerItem.error {
                    MSLogger.error("PhotoBrowserVideoCell Player item failed: \(String(describing: error))")
                    MSAlert.showToast(title: error.localizedDescription)
                    self.controlBar.isHidden = true
                    self.videoContainerView.isHidden = true
                    self.imageView.isHidden = false
                }
            default:
                break
            }
        }
        // Observe rate changes to handle UI state after a system-initiated pause.
        rateObserver = player.observe(\.rate, options: [.old, .new]) { [weak self] _, change in
            guard let self = self else { return }
            let newRate = change.newValue ?? 0
            let oldRate = change.oldValue ?? 0

            if newRate == 0 && oldRate != 0 {
                guard self.isScrubbing == false,
                      self.isSeeking == false,
                      self.isWaitingForPlaybackAfterSeek == false,
                      self.player.timeControlStatus != .waitingToPlayAtSpecifiedRate else {
                    return
                }
                // The player is paused
                self.playOrPauseVideo(play: false)
            }
        }
        timeControlStatusObservation = player.observe(\.timeControlStatus, options: [.new]) { [weak self] _, _ in
            self?.updatePlaybackAfterSeekIfReady()
        }
    }

    func observePlaybackLikelyToKeepUp(_ playerItem: AVPlayerItem) {
        playbackLikelyObservation?.invalidate()
        playbackLikelyObservation = playerItem.observe(\.isPlaybackLikelyToKeepUp, options: [.new]) { [weak self] _, _ in
            self?.updatePlaybackAfterSeekIfReady()
        }
    }

    func updatePlaybackAfterSeekIfReady() {
        guard isWaitingForPlaybackAfterSeek else {
            return
        }
        guard player.timeControlStatus == .playing,
              player.currentItem?.isPlaybackLikelyToKeepUp == true else {
            return
        }
        isWaitingForPlaybackAfterSeek = false
    }
}
