#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioSessionRoute.h>

@protocol AVAudioSessionDelegate;

@interface AVAudioSession(AVAudioSessionDeprecated)
@property (assign, nullable) id<AVAudioSessionDelegate> delegate API_DEPRECATED("No longer supported.", ios(4.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// Makes one with its defaults.
- (nonnull instancetype)init API_DEPRECATED("No longer supported.", ios(3.0, 10.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(watchos, tvos, macos);
- (BOOL)setActive:(BOOL)active withFlags:(NSInteger)flags error:(NSError * _Nullable * _Nullable)outError API_DEPRECATED("No longer supported.", ios(4.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(watchos, tvos, macos);
@property (readonly) BOOL inputIsAvailable API_DEPRECATED("No longer supported.", ios(3.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly) double currentHardwareSampleRate API_DEPRECATED("No longer supported.", ios(3.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly) NSInteger currentHardwareInputNumberOfChannels API_DEPRECATED("No longer supported.", ios(3.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly) NSInteger currentHardwareOutputNumberOfChannels API_DEPRECATED("No longer supported.", ios(3.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, tvos, watchos);
- (BOOL)setPreferredHardwareSampleRate:(double)sampleRate error:(NSError * _Nullable * _Nullable)outError API_DEPRECATED("No longer supported.", ios(3.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(watchos, tvos, macos);
@property (readonly) double preferredHardwareSampleRate API_DEPRECATED("No longer supported.", ios(3.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(3.0, 6.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol AVAudioSessionDelegate <NSObject>
@optional
- (void)beginInterruption;
- (void)endInterruptionWithFlags:(NSUInteger)flags API_AVAILABLE(ios(4.0), watchos(2.0), tvos(9.0));
- (void)endInterruption;
- (void)inputIsAvailableChanged:(BOOL)isInputAvailable;
@end

enum {
    AVAudioSessionInterruptionFlags_ShouldResume API_DEPRECATED("No longer supported.", ios(4.0, 6.0)) API_UNAVAILABLE(watchos, tvos, macos) = 1
};

enum {
    AVAudioSessionSetActiveFlags_NotifyOthersOnDeactivation API_DEPRECATED("No longer supported.", ios(4.0, 6.0)) API_UNAVAILABLE(watchos, tvos, macos) = 1
};

#ifdef __cplusplus
}
#endif
