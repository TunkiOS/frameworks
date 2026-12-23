#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioSessionRoute.h>

@protocol AVAudioSessionDelegate;

/// What was there before iOS 6.
@interface AVAudioSession(AVAudioSessionDeprecated)
/// Hears of interruptions.
@property (assign, nullable) id<AVAudioSessionDelegate> delegate API_DEPRECATED("No longer supported.", ios(4.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// Makes one with its defaults.
- (nonnull instancetype)init API_DEPRECATED("No longer supported.", ios(3.0, 10.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(watchos, tvos, macos);
/// Begins or ends the use of sound, with flags.
- (BOOL)setActive:(BOOL)active withFlags:(NSInteger)flags error:(NSError * _Nullable * _Nullable)outError API_DEPRECATED("No longer supported.", ios(4.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(watchos, tvos, macos);
/// Whether there is something to record from.
@property (readonly) BOOL inputIsAvailable API_DEPRECATED("No longer supported.", ios(3.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// How many samples a second there are now.
@property (readonly) double currentHardwareSampleRate API_DEPRECATED("No longer supported.", ios(3.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// How many channels are recorded now.
@property (readonly) NSInteger currentHardwareInputNumberOfChannels API_DEPRECATED("No longer supported.", ios(3.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// How many channels are played now.
@property (readonly) NSInteger currentHardwareOutputNumberOfChannels API_DEPRECATED("No longer supported.", ios(3.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// Sets how many samples a second the app wants.
- (BOOL)setPreferredHardwareSampleRate:(double)sampleRate error:(NSError * _Nullable * _Nullable)outError API_DEPRECATED("No longer supported.", ios(3.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(watchos, tvos, macos);
/// How many samples a second the app wants.
@property (readonly) double preferredHardwareSampleRate API_DEPRECATED("No longer supported.", ios(3.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

#ifdef __cplusplus
extern "C" {
#endif

/// Hears of interruptions, as notifications tell of them now. It isn't called here.
API_DEPRECATED("No longer supported.", ios(3.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol AVAudioSessionDelegate <NSObject>
@optional
/// The app is interrupted.
- (void)beginInterruption;
/// The interruption is over, and the flags say whether to go on.
- (void)endInterruptionWithFlags:(NSUInteger)flags API_AVAILABLE(ios(4.0), watchos(2.0), tvos(9.0));
/// The interruption is over.
- (void)endInterruption;
/// There is something to record from now, or no longer.
- (void)inputIsAvailableChanged:(BOOL)isInputAvailable;
@end

enum {
    /// The app should go on.
    AVAudioSessionInterruptionFlags_ShouldResume API_DEPRECATED("No longer supported.", ios(4.0, 6.0)) API_UNAVAILABLE(watchos, tvos, macos) = 1
};

enum {
    /// Other apps are told that they can go on.
    AVAudioSessionSetActiveFlags_NotifyOthersOnDeactivation API_DEPRECATED("No longer supported.", ios(4.0, 6.0)) API_UNAVAILABLE(watchos, tvos, macos) = 1
};

#ifdef __cplusplus
}
#endif
