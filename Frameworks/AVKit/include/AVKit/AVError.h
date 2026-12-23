#import <Foundation/Foundation.h>

/// The domain of AVKit's errors.
extern NSString *const AVKitErrorDomain API_AVAILABLE(ios(9.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos, macos);

/// What went wrong in AVKit.
typedef NS_ENUM(NSInteger, AVKitError) {
    /// Something else.
    AVKitErrorUnknown = -1000,
    /// Picture in picture could not start.
    AVKitErrorPictureInPictureStartFailed API_UNAVAILABLE(watchos) = -1001,
    /// The content has no rating.
    AVKitErrorContentRatingUnknown API_AVAILABLE(tvos(13.0)) API_UNAVAILABLE(ios, visionos, watchos) = -1100,
    /// The device's passcode keeps the content from being shown.
    AVKitErrorContentDisallowedByPasscode API_AVAILABLE(tvos(13.0)) API_UNAVAILABLE(ios, visionos, watchos) = -1101,
    /// A profile keeps the content from being shown.
    AVKitErrorContentDisallowedByProfile API_AVAILABLE(tvos(13.0)) API_UNAVAILABLE(ios, visionos, watchos) = -1102,
    /// A recording failed.
    AVKitErrorRecordingFailed API_UNAVAILABLE(watchos) API_UNAVAILABLE(ios, tvos, visionos) = -1200,
} API_AVAILABLE(ios(9.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos, macos);
