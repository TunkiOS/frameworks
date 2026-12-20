# Objective-C framework provider inventory

Compatibility baseline: Xcode 27.3 macOS, iOS, iOS Simulator and Mac Catalyst SDKs. The loader and package snapshot is `44a207c00`. The generated install-name inventory contains 398 framework/platform/install-name records and 72 Objective-C framework candidates. Candidates include mixed C and Objective-C interfaces and public categories.

Compiler extraction completed for all 436 applicable framework/target combinations with no skipped headers. The declaration range is the minimum and maximum public Objective-C/C header declaration count over those targets. The applicable declaration and documented export ranges are computed by the target-specific coverage tool. Unmatched exports are all SDK export names that have no matching C/Objective-C declaration in that scan; they require Swift-overlay or undocumented-export classification during each framework audit. Swift overlay symbols require the separate per-framework Swift graph audit.

The framework names are joined from actual loader provider-name mapping and installed SDK linker stub metadata. The declaration counts below are maximum source-header interface and protocol name counts across platforms; the ABI scanner uses compiler-extracted target-specific declarations for final coverage. Provider products can supply many frameworks and re-export neighboring frameworks.

## Objective-C framework identities

| Framework | SDK platforms | Provider products | Interfaces | Protocols | SDK declaration range | Applicable declarations | Documented C/ObjC exports | Unmatched exports | Status |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| AVFAudio | iOS, Simulator, Catalyst, macOS | PerryAVFoundation | 76 | 7 | 1344–1352 | 1112–1338 | 218–302 | 308–395 | Pending |
| AVFoundation | iOS, Simulator, Catalyst, macOS | PerryAVFoundation | 289 | 40 | 4632–4649 | 4173–4518 | 1608–1654 | 1458–1733 | Pending |
| AVKit | iOS, Simulator, Catalyst, macOS | PerryAppKit, PerryUIKit | 25 | 13 | 176–348 | 165–283 | 14–47 | 200–482 | Pending |
| Accessibility | iOS, Simulator, Catalyst, macOS | PerryUIKit | 30 | 5 | 214–231 | 204–231 | 83–93 | 366–372 | Pending |
| AdSupport | iOS, Simulator, Catalyst, macOS | PerryUIKit | 1 | 0 | 4 | 4 | 2 | 0 | Pending |
| AppKit | Catalyst, macOS | PerryAppKit | 334 | 149 | 10769–12318 | 469–12315 | 162–2182 | 9266–10430 | NSColorSpace and shared color operations in PRs 117 / 871; remaining API pending |
| AppTrackingTransparency | iOS, Simulator, Catalyst, macOS | PerryUIKit | 1 | 0 | 11 | 10–11 | 4 | 2 | Pending |
| AppleScriptKit | macOS | PerryAppKit | 1 | 0 | 2 | 2 | 2 | 318 | Pending |
| AudioToolbox | iOS, Simulator, Catalyst, macOS | PerryAudioToolbox | 19 | 3 | 2623–3138 | 2584–3092 | 331–381 | 1625–1787 | Pending |
| AuthenticationServices | iOS, Simulator, Catalyst, macOS | No provider on variant, PerryUIKit | 78 | 26 | 615–794 | 588–717 | 172–177 | 2710–3161 | Pending |
| BackgroundAssets | iOS, Simulator, Catalyst, macOS | PerryBackgroundAssets | 7 | 4 | 149 | 149 | 22 | 380 | Pending |
| BackgroundTasks | iOS, Simulator, Catalyst, macOS | PerryBackgroundTasks | 11 | 0 | 50 | 1–50 | 0–23 | 1–7 | Initial local port; ABI gaps pending |
| CallKit | iOS, Simulator, Catalyst, macOS | PerryCallKit | 21 | 3 | 212–213 | 19–213 | 2–47 | 195–238 | Pending |
| CarPlay | iOS, Simulator, Catalyst | PerryCarPlay | 93 | 18 | 1010 | 1010 | 202 | 115–143 | Initial role constants; full ABI pending |
| CloudKit | iOS, Simulator, Catalyst, macOS | PerryCloudKit | 96 | 3 | 781 | 781 | 197 | 4353–4357 | Pending |
| CoreAudio | iOS, Simulator, Catalyst, macOS | PerryAudioToolbox | 3 | 0 | 278–631 | 278–630 | 1–59 | 419–633 | Pending |
| CoreBluetooth | iOS, Simulator, Catalyst, macOS | PerryCoreBluetooth | 2 | 3 | 309 | 282–307 | 67–76 | 739–754 | Existing partial native framework |
| CoreData | iOS, Simulator, Catalyst, macOS | PerryCoreData | 64 | 3 | 913–928 | 911–927 | 209–220 | 1185–1195 | Pending |
| CoreImage | iOS, Simulator, Catalyst, macOS | PerryQuartzCore | 32 | 197 | 1974–1987 | 1938–1985 | 362–375 | 223–268 | Separate graphics framework; pending |
| CoreLocation | iOS, Simulator, Catalyst, macOS | PerryCoreLocation | 23 | 3 | 343 | 298–339 | 41–50 | 335–358 | Pending |
| CoreMIDI | iOS, Simulator, Catalyst, macOS | PerryCoreMIDI | 19 | 1 | 885 | 871–883 | 187–200 | 42–48 | Existing partial native framework |
| CoreMotion | iOS, Simulator, Catalyst, macOS | PerryGameController | 38 | 4 | 380 | 211–358 | 35–71 | 759–936 | Pending |
| CoreSpotlight | iOS, Simulator, Catalyst, macOS | PerryCoreSpotlight | 15 | 1 | 342 | 337–339 | 43–44 | 2282–2316 | Pending |
| CoreTelephony | iOS, Simulator, Catalyst, macOS | PerryCoreTelephony | 13 | 3 | 131 | 24–131 | 0–46 | 2748–3033 | Initial local port; ABI gaps pending |
| CoreText | iOS, Simulator, Catalyst, macOS | PerryAppKit, PerryUIKit | 0 | 1 | 2029 | 2007–2023 | 314–328 | 624–703 | Pending |
| CoreWLAN | Catalyst, macOS | PerryCoreWLAN | 8 | 1 | 241 | 11–241 | 0–45 | 111–390 | Existing partial native framework |
| DeviceCheck | iOS, Simulator, Catalyst, macOS | PerryDeviceCheck | 2 | 0 | 17 | 17 | 5 | 6 | Native ABI and Perry fixture verified; PRs 112 / 867 |
| Foundation | iOS, Simulator, Catalyst, macOS | PerryFoundation | 275 | 44 | 6192–7454 | 5983–7415 | 810–1193 | 15414–15583 | Range ABI and shared module in PRs 114 / 868; remaining Foundation pending |
| GLKit | iOS, Simulator, macOS | PerryUIKit | 17 | 3 | 430–480 | 430–480 | 91–95 | 53 | Pending |
| GameController | iOS, Simulator, Catalyst, macOS | PerryGameController | 48 | 24 | 946–974 | 920–946 | 435–452 | 854–875 | Pending |
| GameKit | iOS, Simulator, Catalyst, macOS | PerryGameKit | 43 | 22 | 873–876 | 817–874 | 95 | 3457–6913 | Pending |
| GameplayKit | iOS, Simulator, Catalyst, macOS | PerrySceneKit | 8 | 7 | 476 | 476 | 116 | 71 | Pending |
| HIToolbox | macOS | PerryAppKit | 0 | 2 | 6377 | 6377 | 241 | 960 | Pending |
| IOBluetooth | macOS | PerryIOBluetooth | 20 | 8 | 3569 | 3569 | 243 | 578 | Pending |
| IOKit | iOS, Simulator, Catalyst, macOS | PerryIOKit | 32 | 0 | 15621 | 15583–15620 | 348–385 | 1809–2032 | Pending |
| IOSurface | iOS, Simulator, Catalyst, macOS | PerryIOSurface | 1 | 0 | 204–206 | 204–206 | 107–109 | 210–328 | Pending |
| ImageCaptureCore | iOS, Simulator, Catalyst, macOS | PerryImageCaptureCore | 16 | 5 | 618–620 | 355–602 | 54–87 | 8–23 | Pending |
| Intents | iOS, Simulator, Catalyst, macOS | PerryIntents | 313 | 75 | 3237 | 820–3236 | 203–703 | 4795–5445 | Pending |
| JavaScriptCore | iOS, Simulator, Catalyst, macOS | PerryJavaScriptCore | 5 | 2 | 325 | 325 | 134 | 5776–5851 | Pending |
| LocalAuthentication | iOS, Simulator, Catalyst, macOS | PerryLocalAuthentication | 18 | 1 | 197 | 189–194 | 38 | 88–256 | Initial local port; ABI gaps pending |
| MapKit | iOS, Simulator, Catalyst, macOS | PerryMapKit, PerryMapKitAppKit | 87 | 8 | 869–953 | 862–952 | 271–293 | 2174–2264 | Pending |
| MediaAccessibility | iOS, Simulator, Catalyst, macOS | PerryMediaAccessibility | 3 | 0 | 81 | 81 | 40 | 317 | Pending |
| MediaPlayer | iOS, Simulator, Catalyst, macOS | PerryMediaPlayer | 62 | 6 | 540–712 | 273–712 | 134–237 | 1977–2320 | Pending |
| MessageUI | iOS, Simulator, Catalyst | PerryUIKit | 4 | 3 | 63 | 63 | 13 | 355–743 | Pending |
| Metal | iOS, Simulator, Catalyst, macOS | PerryMetal | 154 | 79 | 2618–3478 | 2586–3451 | 231–351 | 718–1129 | Pending |
| MetalKit | iOS, Simulator, Catalyst, macOS | PerryAppKit, PerryUIKit | 6 | 1 | 108–112 | 107–112 | 35 | 7 | Pending |
| MetricKit | iOS, Simulator, Catalyst, macOS | PerryMetricKit | 37 | 1 | 221 | 206–221 | 72–75 | 1364–1368 | Initial local port; ABI gaps pending |
| ModelIO | iOS, Simulator, Catalyst, macOS | PerryModelIO | 66 | 11 | 870 | 866–870 | 153 | 50 | Pending |
| Network | iOS, Simulator, Catalyst, macOS | PerryNetwork | 1 | 0 | 781 | 765–781 | 428–440 | 17532–17631 | Pending |
| OSAKit | macOS | PerryAppKit | 5 | 0 | 110 | 110 | 31 | 333 | Pending |
| OSLog | iOS, Simulator, Catalyst, macOS | PerryOSLog | 9 | 2 | 80 | 77–80 | 18 | 51–53 | Pending |
| OpenDirectory | macOS | PerryOpenDirectory | 10 | 1 | 218 | 218 | 73 | 530 | Pending |
| OpenGLES | iOS, Simulator | PerryUIKit | 2 | 1 | 1588–1589 | 1588–1589 | 453 | 36–37 | Pending |
| PDFKit | iOS, Simulator, Catalyst, macOS | PerryQuartz | 29 | 3 | 586–746 | 586–746 | 162–224 | 82–85 | Pending |
| PrintCore | macOS | PerryCoreGraphics | 0 | 3 | 590 | 590 | 119 | 303 | Pending |
| PushKit | iOS, Simulator, Catalyst, macOS | PerryPushKit | 4 | 1 | 24 | 21–24 | 9–11 | 7 | Documented native ABI and Perry fixture verified; PRs 118 / 872 |
| QuartzCore | iOS, Simulator, Catalyst, macOS | PerryQuartzCore | 34 | 7 | 611–619 | 560–618 | 183–191 | 1218–1914 | Timing and dynamic range in PRs 116 / 870; remaining ABI pending |
| QuickLook | iOS, Simulator, Catalyst, macOS | PerryQuickLook | 5 | 0 | 64 | 64 | 16 | 631–684 | Pending |
| QuickLookUI | macOS | PerryQuartz | 8 | 3 | 61 | 61 | 12 | 311 | Pending |
| SafariServices | iOS, Simulator, Catalyst, macOS | PerryUIKit | 15 | 2 | 89–131 | 87–131 | 30–34 | 53–492 | Pending |
| SceneKit | iOS, Simulator, Catalyst, macOS | PerrySceneKit | 75 | 16 | 1507–1528 | 1503–1528 | 252–264 | 191–219 | Pending |
| SecurityInterface | macOS | PerryAppKit | 10 | 0 | 126 | 126 | 20 | 51 | Pending |
| ServiceManagement | Catalyst, macOS | PerryUniformTypeIdentifiers | 1 | 0 | 40–41 | 40–41 | 13–14 | 20–21 | Pending |
| Social | iOS, Simulator, Catalyst, macOS | PerryUIKit | 4 | 0 | 36–62 | 36–62 | 9–13 | 140–207 | Pending |
| SpriteKit | iOS, Simulator, Catalyst, macOS | PerrySceneKit | 4 | 0 | 930–958 | 930–953 | 96 | 90–94 | Shared SpriteKitPrivate module on swift-sprite (transitions, tile rules); all 43 headers and classes native (stub behavior except SKTransition); SpriteView overlay and behavior pending |
| StoreKit | iOS, Simulator, Catalyst, macOS | PerryStoreKit | 22 | 7 | 343–347 | 231–343 | 54–92 | 2496–2577 | Pending |
| UIKit | iOS, Simulator, Catalyst | PerryUIKit | 556 | 205 | 10537–10576 | 10238–10456 | 1722–1814 | 18879–18902 | Existing partial native framework |
| UniformTypeIdentifiers | iOS, Simulator, Catalyst, macOS | PerryUniformTypeIdentifiers | 4 | 0 | 187 | 187 | 145 | 102–110 | Pending |
| UserNotifications | iOS, Simulator, Catalyst, macOS | PerryUserNotifications | 22 | 2 | 218 | 205–218 | 47–49 | 152–154 | Pending |
| VideoToolbox | iOS, Simulator, Catalyst, macOS | PerryVideoToolbox | 15 | 2 | 514–742 | 498–740 | 364–440 | 1033–1332 | Pending |
| WatchConnectivity | iOS, Simulator, Catalyst | PerryWatchConnectivity | 4 | 1 | 79 | 76 | 9 | 78 | Initial local port; ABI gaps pending |
| WebKit | iOS, Simulator, Catalyst, macOS | PerryAppKit, PerryUIKit | 173 | 30 | 864–2738 | 857–2730 | 146–432 | 3150–3445 | Pending |

## Other loader-mapped frameworks and aliases

These identities are checked for documented Objective-C declarations, umbrella dependencies, and C-only or pure Swift API scope. Undocumented and legacy/headerless entries remain in the inventory.

| Framework | SDK platforms | Provider products | Disposition |
| --- | --- | --- | --- |
| AE | Catalyst, macOS | PerryUniformTypeIdentifiers | C or Swift |
| AGL | legacy | PerryOpenGL | undocumented, legacy or headerless |
| ATS | Catalyst, macOS | PerryCoreGraphics | C or Swift |
| ATSUI | macOS | PerryCoreGraphics | C or Swift |
| AVFoundationCF | Catalyst, macOS | PerryAVFoundation | undocumented, legacy or headerless |
| Accelerate | iOS, Simulator, Catalyst, macOS | PerryAccelerate | C or Swift |
| AppSupport | Catalyst, macOS | PerryUIKit | undocumented, legacy or headerless |
| AppSupportUI | macOS | PerryUIKit | undocumented, legacy or headerless |
| ApplePushService | Catalyst, macOS | PerryPushKit | undocumented, legacy or headerless |
| AppleSRP | Catalyst, macOS | PerryAppleSRP | undocumented, legacy or headerless |
| ApplicationServices | Catalyst, macOS | PerryCoreGraphics | umbrella |
| AudioUnit | Catalyst, macOS | PerryAudioToolbox | C or Swift |
| Bom | Catalyst, macOS | PerryBom | undocumented, legacy or headerless |
| CFNetwork | iOS, Simulator, Catalyst, macOS | PerryCFNetwork | C or Swift |
| Carbon | macOS | PerryAppKit | umbrella |
| CarbonCore | Catalyst, macOS | PerryUniformTypeIdentifiers | C or Swift |
| Cocoa | macOS | PerryAppKit | umbrella |
| ColorSyncLegacy | macOS | PerryCoreGraphics | undocumented, legacy or headerless |
| CommonPanels | macOS | PerryAppKit | C or Swift |
| CoreFoundation | iOS, Simulator, Catalyst, macOS | PerryFoundation | C or Swift |
| CoreGraphics | iOS, Simulator, Catalyst, macOS | PerryCoreGraphics | C or Swift |
| CoreMedia | iOS, Simulator, Catalyst, macOS | PerryAVFoundation | C or Swift |
| CoreServices | iOS, Simulator, Catalyst, macOS | PerryUniformTypeIdentifiers | umbrella |
| CoreVideo | iOS, Simulator, Catalyst, macOS | PerryAVFoundation | C or Swift |
| CrashReporterSupport | Catalyst, macOS | PerrySystem | undocumented, legacy or headerless |
| DictionaryServices | Catalyst, macOS | PerryUniformTypeIdentifiers | C or Swift |
| DiskArbitration | Catalyst, macOS | PerryUniformTypeIdentifiers | C or Swift |
| FSEvents | Catalyst, macOS | PerryUniformTypeIdentifiers | C or Swift |
| ForceFeedback | macOS | PerryIOKit | C or Swift |
| GeoServices | Catalyst, macOS | PerryUIKit | undocumented, legacy or headerless |
| HIServices | macOS | PerryCoreGraphics | C or Swift |
| Help | macOS | PerryAppKit | C or Swift |
| IconFoundation | Catalyst, macOS | PerryAppKit | undocumented, legacy or headerless |
| IconServices | Catalyst, macOS | PerryAppKit | undocumented, legacy or headerless |
| ImageCapture | macOS | PerryAppKit | C or Swift |
| ImageIO | iOS, Simulator, Catalyst, macOS | PerryCoreGraphics | C or Swift |
| Ink | macOS | PerryAppKit | undocumented, legacy or headerless |
| IntlPreferences | macOS | PerryAppKit | undocumented, legacy or headerless |
| LaunchServices | Catalyst, macOS | PerryUniformTypeIdentifiers | C or Swift |
| MediaRemote | Catalyst, macOS | PerryMediaPlayer | undocumented, legacy or headerless |
| MediaToolbox | iOS, Simulator, Catalyst, macOS | PerryAVFoundation | C or Swift |
| Metadata | Catalyst, macOS | PerryUniformTypeIdentifiers | C or Swift |
| MobileCoreServices | iOS, Simulator, Catalyst | PerryUniformTypeIdentifiers | C or Swift |
| MobileTimer | Catalyst, macOS | PerryUIKit | undocumented, legacy or headerless |
| MobileTimerSupport | Catalyst, macOS | PerryUIKit | undocumented, legacy or headerless |
| MobileTimerUI | legacy | PerryUIKit | undocumented, legacy or headerless |
| NetAppsUtilities | Catalyst, macOS | PerryUIKit | undocumented, legacy or headerless |
| OSServices | Catalyst, macOS | PerryUniformTypeIdentifiers | C or Swift |
| OpenAL | iOS, Simulator, Catalyst, macOS | PerryOpenAL | C or Swift |
| OpenCL | Catalyst, macOS | PerryOpenCL | C or Swift |
| OpenGL | Catalyst, macOS | PerryOpenGL | C or Swift |
| OpenScripting | macOS | PerryAppKit | C or Swift |
| PackageKit | macOS | PerryUniformTypeIdentifiers | undocumented, legacy or headerless |
| QD | macOS | PerryCoreGraphics | C or Swift |
| Quartz | macOS | PerryQuartz | umbrella |
| SearchKit | Catalyst, macOS | PerryUniformTypeIdentifiers | C or Swift |
| Security | iOS, Simulator, Catalyst, macOS | PerrySecurity | C or Swift |
| SecurityHI | macOS | PerryAppKit | C or Swift |
| SharedFileList | Catalyst, macOS | PerryUniformTypeIdentifiers | C or Swift |
| SoftLinking | Catalyst, macOS | PerrySystem | undocumented, legacy or headerless |
| SpeechRecognition | macOS | PerryAppKit | C or Swift |
| SpeechSynthesis | macOS | PerryCoreGraphics | C or Swift |
| System | Catalyst, macOS | PerrySystem | undocumented, legacy or headerless |
| SystemConfiguration | iOS, Simulator, Catalyst, macOS | PerrySystemConfiguration | C or Swift |
| ToneKit | macOS | PerryUIKit | undocumented, legacy or headerless |
| ToneLibrary | Catalyst, macOS | PerryUIKit | undocumented, legacy or headerless |
| UIKitMacHelper | Catalyst, macOS | PerryAppKit | undocumented, legacy or headerless |
| iPod | macOS | PerryiPod | undocumented, legacy or headerless |
| vImage | iOS, Simulator, Catalyst, macOS | PerryAccelerate | C or Swift |
| vecLib | iOS, Simulator, Catalyst, macOS | PerryAccelerate | C or Swift |
| vmutils | legacy | PerryFoundation | undocumented, legacy or headerless |

## Provider target source inventory

The following static registration counts describe the current provider targets. They supplement the install-name inventory; source targets alone miss split frameworks and SDK header declarations.

## Framework-facing Objective-C providers

| Perry target | Framework API | Classes | Categories | Constants groups | Migration status |
| --- | --- | ---: | ---: | ---: | --- |
| PerryAVFoundation | AVFoundation; CoreMedia, CoreVideo, MediaToolbox (C) | 65 | 1 | 18 | Pending |
| PerryAppKit | AppKit | 302 | 18 | 10 | Existing, partial; initial Private extraction |
| PerryBackgroundAssets | BackgroundAssets | 7 | 0 | 1 | Pending |
| PerryBackgroundTasks | BackgroundTasks | 4 | 0 | 0 | Initial local port; SDK ABI gaps pending |
| PerryCFNetwork | CFNetwork and Foundation networking classes | 34 | 0 | 11 | Pending; split transport from NSObject API |
| PerryCallKit | CallKit | 15 | 0 | 0 | Pending |
| PerryCarPlay | CarPlay (scene-role constants only) | 0 | 0 | 1 | Initial constants-only port; SDK ABI gaps pending |
| PerryCloudKit | CloudKit | 20 | 0 | 1 | Pending |
| PerryCoreBluetooth | CoreBluetooth | 10 | 0 | 1 | Existing; initial Private extraction |
| PerryCoreData | CoreData | 29 | 0 | 5 | Pending |
| PerryCoreLocation | CoreLocation | 17 | 0 | 1 | Pending |
| PerryCoreSpotlight | CoreSpotlight | 3 | 0 | 1 | Pending |
| PerryCoreTelephony | CoreTelephony | 2 | 0 | 1 | Initial local port; SDK ABI gaps pending |
| PerryCoreWLAN | CoreWLAN | 4 | 0 | 0 | Existing with Private module |
| PerryDeviceCheck | DeviceCheck | 2 | 0 | 1 | Native ABI verified; [PR 112](https://github.com/TunkiOS/frameworks/pull/112) |
| PerryFoundation | Foundation; CoreFoundation (C, toll-free bridging) | 258 | 28 | 64 | Pending; foundational dependency |
| PerryGameController | GameController and CoreMotion | 20 | 0 | 2 | Pending; split frameworks |
| PerryGameKit | GameKit | 8 | 0 | 1 | Pending |
| PerryIOBluetooth | IOBluetooth | 8 | 0 | 0 | Pending |
| PerryIOSurface | IOSurface (C and Objective-C) | 1 | 0 | 1 | Pending |
| PerryImageCaptureCore | ImageCaptureCore | 6 | 0 | 4 | Pending |
| PerryIntents | Intents | 22 | 0 | 0 | Pending |
| PerryJavaScriptCore | JavaScriptCore (C and Objective-C) | 4 | 0 | 0 | Pending |
| PerryLocalAuthentication | LocalAuthentication | 1 | 0 | 1 | Initial local port; SDK ABI gaps pending |
| PerryMapKit | MapKit, UIKit variant | 9 | 0 | 1 | Pending; shared with AppKit variant |
| PerryMapKitAppKit | MapKit, AppKit variant | 4 | 0 | 0 | Pending; shared with UIKit variant |
| PerryMapKitShared | MapKit shared categories and implementation | 0 | 6 | 0 | Pending; shared Private module |
| PerryMediaPlayer | MediaPlayer; MediaRemote (private) | 23 | 0 | 3 | Pending; split frameworks |
| PerryMetal | Metal (protocols and classes) | 65 | 14 | 2 | Pending |
| PerryMetricKit | MetricKit | 9 | 0 | 0 | Initial local port; SDK ABI gaps pending |
| PerryMobileWiFi | MobileWiFi (private, CF-style API) | 3 | 0 | 0 | Existing; network state moved to Private module |
| PerryModelIO | ModelIO | 62 | 0 | 1 | Pending |
| PerryOSLog | OSLog (store and entries) | 9 | 0 | 0 | Pending |
| PerryOpenDirectory | OpenDirectory (C and Objective-C) | 4 | 0 | 5 | Pending |
| PerryPushKit | PushKit | 3 | 0 | 2 | Initial local port; SDK ABI gaps pending |
| PerryQuartz | Quartz umbrella, QuickLookUI, PDFKit, ImageKit | 5 | 0 | 0 | Pending; split frameworks |
| PerryQuartzCore | QuartzCore, CoreImage | 49 | 2 | 9 | QuartzCore existing, partial, with Private module; CoreImage pending |
| PerrySceneKit | SceneKit, SpriteKit, GameplayKit | 104 | 46 | 0 | Pending; split frameworks |
| PerryStoreKit | StoreKit (Objective-C API) | 12 | 0 | 1 | Pending |
| PerryUIKit | UIKit | 374 | 17 | 25 | Existing, partial; initial Private extraction |
| PerryUniformTypeIdentifiers | UniformTypeIdentifiers, CoreServices, MobileCoreServices, LaunchServices and Metadata classes | 16 | 0 | 9 | Pending; split framework APIs |
| PerryUserNotifications | UserNotifications | 16 | 0 | 1 | Pending |
| PerryWatchConnectivity | WatchConnectivity | 1 | 0 | 0 | Initial local port; SDK ABI gaps pending |

## Other Objective-C registrations and mixed C providers

These registrations also need review when porting the corresponding C APIs. Their interface classification follows the framework API exposed to applications.

| Perry target | API | Classes | Categories | Constants groups | Classification |
| --- | --- | ---: | ---: | ---: | --- |
| PerryAppleTextureEncoder | libate, OS object implementation | 1 | 0 | 0 | C library |
| PerryCoreGraphics | CoreGraphics, ImageIO, Accessibility, ApplicationServices (includes private Objective-C classes) | 33 | 0 | 9 | Primarily C; classify individual class families before splitting |
| PerryCoreMIDI | CoreMIDI, C API | 0 | 0 | 1 | Existing; packet codecs moved to Private module |
| PerryCoreTextShared | CoreText opaque objects and helpers | 1 | 0 | 1 | C API, internal object |
| PerryDispatch | libdispatch and OS objects | 21 | 0 | 0 | Runtime / C library |
| PerryIOKit | IOKit opaque IOHID and registry objects | 5 | 0 | 1 | C API |
| PerryMediaAccessibility | MediaAccessibility | 0 | 0 | 1 | C API |
| PerryNetwork | Network and libnetwork OS objects | 32 | 0 | 4 | C API and Swift overlay |
| PerryObjCInterop | Perry interop wrappers and categories | 0 | 0 | 0 | Runtime support |
| PerryObjCMacros | Provider macros | 0 | 0 | 0 | Build support |
| PerryObjCRuntime | Objective-C runtime and blocks | 2 | 2 | 0 | Runtime support |
| PerryProviderGenerator | Provider entry-point generator | 0 | 0 | 0 | Build support |
| PerryQuickLook | QuickLook thumbnails (opaque objects) | 1 | 0 | 1 | Primarily C API; QuickLookUI is in PerryQuartz |
| PerrySecurity | Security opaque CF-style objects | 24 | 0 | 6 | C API; classify separate Objective-C classes |
| PerrySystemConfiguration | SystemConfiguration opaque objects | 6 | 0 | 1 | C API |
| PerryVideoToolbox | VideoToolbox | 0 | 0 | 1 | C API |

## Other provider targets

The following remaining provider products are C or Swift providers. Product names may differ from their source target names. Existing C-only or Swift functionality still needs its own migration when a Darwin framework requires it.

- `PerryAccelerate`, `PerryAppleSRP`, `PerryAudioToolbox`, `PerryBom`, `PerryCXX`, `PerryCarbon`, `PerryExecShim`, `PerryLowHeap`, `PerryMobileDevice`, `PerryOpenAL`, `PerryOpenCL`, `PerryOpenGL`, `PerryStdCXX`, `PerrySystem`, `PerryWebExtension`, `Perrybz2`, `Perrycompression`, `Perrycrypto`, `Perrycups`, `Perrycurl`, `Perryexpat`, `Perryffi`, `PerryiPod`, `Perryiconv`, `Perryicucore`, `Perryncurses`, `Perryresolv`, `Perrysqlite3`, `Perrysteam_api`, `Perryxar`, `Perryxml2`, `Perryz`

## Coverage and completion

- Require all documented API declarations, symbols, type layouts, selectors and other public ABI for each applicable target.
- Record undocumented exports separately. SDK content is generated locally from headers and linker stubs and stays out of the repository.
- Native framework and shared Private module verification must include both runtime adapters, portable tests and target-specific SDK build and ABI checks.
- Backend implementation work belongs to the separate platform task. Add PAL contracts as needed and test them using fakes.

### Reproduce

The provider repository contains `Scripts/sdk-scan/inventory.py`, which uses the same C provider-name mapping as the loader. The SDKScan coverage command compares the generated reference and replacement manifests with actual exported symbols. SDK scans and machine-readable reports are written under `.build/provider-inventory` and `.build/abi-coverage`. To reproduce the documented and unmatched export counts, run `sdk-scan coverage` for each target reference manifest, using that manifest as both inputs and an empty regular file for `--symbols`. The resulting documented and other-reference export lists provide the per-target counts without storing SDK headers or stubs.

### Verified starting point

DeviceCheck has 17 documented SDK declarations and five documented exports verified on seven target triples. The native ABI test uses an SDK-compiled client; the shared module passes Linux tests and the provider builds against the direct Private product. See [PR 112](https://github.com/TunkiOS/frameworks/pull/112).

The eight initial small framework ports and initial AppKit, UIKit, CoreBluetooth, CoreMIDI and MobileWiFi Private extractions are local migration starting points. Remaining SDK ABI gaps are tracked through individual framework audits.

### Phase 3 progress

| Framework | Native framework PR | Perry adapter PR | Verified scope |
| --- | --- | --- | --- |
| DeviceCheck | [112](https://github.com/TunkiOS/frameworks/pull/112) | [867](https://github.com/MillerTechnologyPeru/Perry/pull/867) | 17 documented declarations and 5 native exports across seven SDK targets; SDK fixture passes on Linux |
| Foundation | [114](https://github.com/TunkiOS/frameworks/pull/114) | [868](https://github.com/MillerTechnologyPeru/Perry/pull/868) | Four range exports across seven SDK targets and matching Linux fixture; full Foundation ABI pending |
| CoreGraphics | [115](https://github.com/TunkiOS/frameworks/pull/115) | [869](https://github.com/MillerTechnologyPeru/Perry/pull/869) | 17 affine transform exports across seven SDK targets; matching Linux fixture; remaining geometry and drawing APIs pending |
| QuartzCore | [116](https://github.com/TunkiOS/frameworks/pull/116) | [870](https://github.com/MillerTechnologyPeru/Perry/pull/870) | Shared timing, spring and range preferences; current macOS header scan has 60 missing declarations, 511 differences and 10 missing exports |
| AppKit | [117](https://github.com/TunkiOS/frameworks/pull/117) | [871](https://github.com/MillerTechnologyPeru/Perry/pull/871) | NSColorSpace and shared color operations pass native and Linux tests; current macOS scan has 11,258 missing declarations, 315 differences and 2,134 missing exports |
| PushKit | [118](https://github.com/TunkiOS/frameworks/pull/118) | [872](https://github.com/MillerTechnologyPeru/Perry/pull/872) | Zero missing or differing documented declarations and exports across seven targets; exact SDK install names; native and shared Perry fixture verification passes |

The current SDK header scan for QuartzCore and AppKit covers the arm64 macOS
builds. The partial ports have not reached the complete framework ABI gate.
