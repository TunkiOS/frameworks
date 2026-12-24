import Foundation
import IOSurface

// What the system offers people who need sound described, lights dimmed or music felt. None of it is switched on
// here, and there is nothing to switch it on with.

/// The characteristics an audio track should have to be preferred. There are none: nobody asked for described video.
@_cdecl("MAAudibleMediaCopyPreferredCharacteristics")
public func preferredAudibleCharacteristics() -> Unmanaged<CFArray> {
    Unmanaged.passRetained([String]() as CFArray)
}

/// Whether video with flashing lights should be dimmed. It never is.
@c @implementation
public func MADimFlashingLightsEnabled() -> Bool { false }

@objc @implementation
extension __MAFlashingLightsProcessorResult {
    /// Whether the surface was looked at for flashing lights.
    var surfaceProcessed: Bool { false }
    /// How much the picture was dimmed, from 0 to 1.
    var mitigationLevel: Float { 0 }
    /// How strong the flashing in the picture was, from 0 to 1.
    var intensityLevel: Float { 0 }
}

@objc @implementation
extension MAFlashingLightsProcessor {
    /// Whether surfaces like this one can be processed. None can: there is no dimming here.
    @objc(canProcessSurface:)
    func canProcessSurface(_ surface: IOSurfaceRef) -> Bool { false }

    /// Answers a result that says the surface was left alone. The surface written to is not touched.
    @objc(processSurface:outSurface:timestamp:options:)
    func __processSurface(_ inSurface: IOSurfaceRef, outSurface: IOSurfaceRef, timestamp: CFAbsoluteTime,
                          options: [MAFlashingLightsProcessor.OptionKey: Any]?) -> __MAFlashingLightsProcessorResult {
        __MAFlashingLightsProcessorResult()
    }
}

@objc @implementation
extension MAMusicHapticsManager {
    @nonobjc private static let manager = (MAMusicHapticsManager.self as NSObject.Type).init() as! MAMusicHapticsManager

    /// The one manager of a process.
    @objc(sharedManager)
    class var shared: MAMusicHapticsManager { manager }

    /// Whether music is being played as haptics. It never is.
    var isActive: Bool { false }

    /// Asks whether a recording has a haptic track. The answer, given later on another thread, is always no.
    @objc(checkHapticTrackAvailabilityForMediaMatchingCode:completionHandler:)
    func checkHapticTrackAvailabilityForMedia(matchingCode internationalStandardRecordingCode: String,
                                              completionHandler: (@Sendable (Bool) -> Void)?) {
        guard let completionHandler else { return }
        DispatchQueue.global().async { completionHandler(false) }
    }

    /// Registers a block to call when haptics start or stop for a track. It is never called; the token is for removing it.
    @objc(addStatusObserver:)
    func addStatusObserver(_ statusHandler: @escaping (String, Bool) -> Void) -> (any NSCopying)? {
        NSUUID()
    }

    /// Removes a block registered with `addStatusObserver(_:)`.
    @objc(removeStatusObserver:)
    func removeStatusObserver(_ registrationToken: any NSCopying) {}
}
