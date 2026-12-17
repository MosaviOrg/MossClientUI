//
//  MediaAuthManager.swift
//  MossClientUI
//

import UIKit
import MossKit
import Foundation
import HXPhotoPicker
import AVFoundation

/// Media auth(camera microphone album...)
public class MediaAuthManager {
    public class func checkCameraPermission(
        completion: @escaping (Bool) -> Void,
        noAuthCompletion: (() -> Void)? = nil
    ) {
        AssetPermissionsUtil.requestCameraAccess { isGranted in
            if isGranted {
                completion(true)
            } else {
                completion(false)
                self.showCameraNoAuthAlert(completion: noAuthCompletion)
            }
        }
    }

    public class func showCameraNoAuthAlert(completion: (() -> Void)? = nil) {
        MSAlert.showAlert(
            title: String.clientUI("system_popup_camera_title"),
            message: String.clientUI("system_popup_camera_desc"),
            rightActionTitle: String.clientUI("system_popup_set")
        ) {
            completion?()
        } rightHandler: {
            completion?()
            UIApplication.openSettingsURL()
        }
    }

    public class func checkRecordPermission(
        completion: @escaping (Bool) -> Void,
        noAuthCompletion: (() -> Void)? = nil
    ) {
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            DispatchQueue.asyncMain {
                if granted {
                    completion(true)
                } else {
                    completion(false)
                    self.showRecordNoAuthAlert(completion: noAuthCompletion)
                }
            }
        }
    }

    public class func showRecordNoAuthAlert(completion: (() -> Void)? = nil) {
        MSAlert.showAlert(
            title: String.clientUI("system_popup_microphone_title"),
            message: String.clientUI("system_popup_microphone_desc"),
            rightActionTitle: String.clientUI("system_popup_set")
        ) {
            completion?()
        } rightHandler: {
            completion?()
            UIApplication.openSettingsURL()
        }
    }

}
