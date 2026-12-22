#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

/// The name of a sound file.
typedef NSString *UNNotificationSoundName __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

/// What is played with a notification.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos)
@interface UNNotificationSound : NSObject <NSCopying, NSSecureCoding>
/// The usual sound.
@property (readonly, copy, atomic, class) UNNotificationSound * _Nonnull defaultSound;
/// The usual ringtone.
@property (readonly, copy, atomic, class) UNNotificationSound *defaultRingtoneSound API_AVAILABLE(ios(15.2)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos);
/// The usual sound of critical notifications.
@property (readonly, copy, atomic, class) UNNotificationSound *defaultCriticalSound API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(tvos);
/// The usual sound of critical notifications with a volume from 0 to 1.
+ (nonnull instancetype)defaultCriticalSoundWithAudioVolume:(float)volume API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(tvos);
/// A sound file of the program.
+ (nonnull instancetype)soundNamed:(nonnull UNNotificationSoundName)name API_UNAVAILABLE(watchos, tvos);
/// A sound file of the program, played as a ringtone.
+ (nonnull instancetype)ringtoneSoundNamed:(nonnull UNNotificationSoundName)name API_AVAILABLE(ios(15.2)) API_UNAVAILABLE(macos, watchos, tvos, macCatalyst);
/// A sound file of the program for a critical notification.
+ (nonnull instancetype)criticalSoundNamed:(nonnull UNNotificationSoundName)name API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(watchos, tvos);
/// A sound file of the program for a critical notification, with a volume from 0 to 1.
+ (nonnull instancetype)criticalSoundNamed:(nonnull UNNotificationSoundName)name withAudioVolume:(float)volume API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(watchos, tvos);
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
