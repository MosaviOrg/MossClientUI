# MossClientUI

A Swift package of shared UI components for the Mosavi client. It supports iOS 15+
and uses a Swift 5.9 package manifest. Reusable presentation and interaction live
in the SDK; business state, uploads, and navigation stay in the host App.

## Components

* `Base`: base views, cells, controllers, navigation layout, and loading.
* `Components`: search, avatar, input, selection, progress, and key display components.
* `Presentation`: alerts, toasts, action sheets, and overlays.
* `Media`: image and video preview, image editing, photo picking, camera capture, permissions, and saving.
* `Web`: web view controller, navigation container, and transitions.
* `Support` / `Resources`: host environment, time formatting, haptics, and component resources.

## Installation

Link the `MossClientUI` product to the App target and import it:

```swift
import MossClientUI
```

[Package.swift](Package.swift) brings in the remote MossClientCore `0.8.12`
(including Core and Net) and MossKit `2.0.2`. The manifest is the source of truth
for dependencies and version constraints; see
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for licenses.

Before creating pages, the host must configure Net's `NetworkEnvironment`.
Loading states in `BaseViewController` use `beginLoading()` / `endLoading()`.

Configure [ClientUIEnvironment](Sources/MossClientUI/Support/ClientUIEnvironment.swift)
as needed. Each provider is read when it is used:

* `isDarkInterfaceStyleProvider`: the host's dark mode; defaults to UIKit's current appearance.
* `languageCodeProvider`: the host's language code; defaults to the SDK's preferred language.
* `canOpenCamera`: a business check before taking photos; defaults to continuing with the system permission flow.
* `webExternalPathExtensionsProvider`: file extensions that must open in an external browser; defaults to an empty array.

When navigation bar height fixes are needed, the host calls
`MOSSNavigationBarHeightFixer.installIfNeeded(navigationControllerTypes:)`
explicitly. Component logs use Core's `MSLogger` directly.

## Media and Resources

* Preview models implement `ImagePreviewItem` / `VideoPreviewItem`. The shared preview menu uses `setupDefaultPreviewMenu(handleQRCodeContent:)`; QR code handling is delegated through the `handleQRCodeContent` callback.
* The image editor selects its size through `TargetImageSize` and returns the result through `finishBlock`.
* `LoadingImageView` takes a Lottie file path from the host.
* Images and colors live in `Resources/Assets.xcassets`, grouped into `Images` / `Colors`. The SDK ships its own localizations (en, ja, zh-Hans, zh-Hant, ms, ru, th) and falls back to English when a language is missing.
* `UIColor.resolvedAppearanceColor` returns a static color for the current appearance; re-resolve from the original dynamic color after the theme changes.
* The host must provide camera, microphone, and photo library usage descriptions. Saving on Mac uses the system share sheet and does not call the photo library completion callback.

## Testing and Releases

[Tests/MossClientUITests](Tests/MossClientUITests) covers components, media
preview, and resources, and requires an iOS Simulator. Visuals, permissions,
playback, and Mac sharing must be verified in the host App.

* Pull requests use the [template](.github/pull_request_template.md); `PR Metadata` checks the required sections and testing record. Explain any checks that were not run.
* After a pull request is merged into `main`, `Auto Tag` creates an annotated tag on the merge commit. It increments the patch version by default and uses `0.1.0` when no version exists.
* `Release-Tag:` in the pull request description can request a higher `x.y.z` version without a `v` prefix. Existing tags are never overwritten.
* The workflows do not build or test the SDK; record verification results accurately in the pull request.

## License

Copyright (C) 2026 Mosavi

MossClientUI is licensed under the GNU Affero General Public License v3.0.
See [LICENSE](LICENSE). Third-party components remain subject to their own
licenses; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Code of Conduct and Trademarks

Everyone taking part in this project is expected to follow the
[Code of Conduct](CODE_OF_CONDUCT.md). "Mosavi", the Mosavi logo, and the
Mosavi app icons are trademarks and are not licensed under the AGPL; see
[TRADEMARKS.md](TRADEMARKS.md) before publishing a fork.
