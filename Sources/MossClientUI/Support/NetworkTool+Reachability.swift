//
//  NetworkTool+Reachability.swift
//  MossClientUI
//

import MossClientCore
import MossClientNet

extension NetworkTool {
    /// Checks whether the network is currently available; shows a toast only when there is definitely no network and showToast is true.
    public static func isReachability(showToast: Bool = false) -> Bool {
        guard let status = AppNetworkListener.currentStatus() else {
            return false
        }
        if status == .unavailable {
            if showToast {
                MSAlert.showNetworkErrorToast()
            }
            return false
        }
        return true
    }
}
