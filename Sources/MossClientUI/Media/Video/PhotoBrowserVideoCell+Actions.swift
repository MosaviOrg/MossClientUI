//
//  PhotoBrowserVideoCell+Actions.swift
//  MossClientUI
//

import UIKit
import AVFoundation
import MossKit

extension PhotoBrowserVideoCell {

    // MARK: Action
    @objc func closeButtonAction() {
        photoBrowser?.dismiss()
    }

    @objc func controlBarPanAction(_ gesture: UIPanGestureRecognizer) {
        // Only used to keep drags inside the control bar from triggering outer paging.
    }

    @objc func sliderTouchDown(_ sender: UISlider) {
        let shouldResumeAfterScrub = isPlaying || (isSeeking && wasPlayingBeforeScrub)
        seekGeneration += 1
        isSeeking = false
        isWaitingForPlaybackAfterSeek = false
        isScrubbing = true
        wasPlayingBeforeScrub = shouldResumeAfterScrub
        player.currentItem?.cancelPendingSeeks()
        player.pause()
    }

    @objc func sliderValueChanged(_ sender: UISlider) {
        if isScrubbing == false {
            sliderTouchDown(sender)
        }
        updateCurrentTimeUI(seconds: Double(sender.value), syncSlider: false)
    }

    @objc func sliderTouchEnded(_ sender: UISlider) {
        guard isScrubbing else {
            return
        }
        isScrubbing = false
        seek(to: Double(sender.value), resumeAfterSeek: wasPlayingBeforeScrub)
    }

    private func seek(to seconds: Double, resumeAfterSeek: Bool) {
        seekGeneration += 1
        let currentSeekGeneration = seekGeneration
        isSeeking = true
        player.currentItem?.cancelPendingSeeks()
        let targetTime = CMTime(seconds: seconds, preferredTimescale: 600)
        player.seek(to: targetTime) { [weak self] finished in
            DispatchQueue.asyncMain {
                guard let self else { return }
                guard self.seekGeneration == currentSeekGeneration else {
                    return
                }
                self.isSeeking = false
                if finished {
                    self.updateCurrentTimeUI(seconds: seconds, syncSlider: true)
                }
                if finished, resumeAfterSeek {
                    self.isWaitingForPlaybackAfterSeek = true
                    self.setupAudioSession()
                    self.player.play()
                    self.playIcon.isHidden = true
                    self.updatePlaybackAfterSeekIfReady()
                } else if resumeAfterSeek == false {
                    self.playIcon.isHidden = self.isPanningVideo
                }
                self.wasPlayingBeforeScrub = false
            }
        }
    }

    func updateCurrentTimeUI(seconds: Double, syncSlider: Bool) {
        guard seconds.isFinite else {
            return
        }
        if syncSlider {
            slider.value = Float(seconds)
        }
        currentTimeLabel.text = seconds.formattedDurationString
    }
}
