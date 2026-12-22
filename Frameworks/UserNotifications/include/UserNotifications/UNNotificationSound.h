#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

typedef NSString *UNNotificationSoundName __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos)
@interface UNNotificationSound : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, atomic, class) UNNotificationSound * _Nonnull defaultSound;
@property (readonly, copy, atomic, class) UNNotificationSound *defaultRingtoneSound API_AVAILABLE(ios(15.2)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos);
@property (readonly, copy, atomic, class) UNNotificationSound *defaultCriticalSound API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(tvos);
+ (nonnull instancetype)defaultCriticalSoundWithAudioVolume:(float)volume API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(tvos);
+ (nonnull instancetype)soundNamed:(nonnull UNNotificationSoundName)name API_UNAVAILABLE(watchos, tvos);
+ (nonnull instancetype)ringtoneSoundNamed:(nonnull UNNotificationSoundName)name API_AVAILABLE(ios(15.2)) API_UNAVAILABLE(macos, watchos, tvos, macCatalyst);
+ (nonnull instancetype)criticalSoundNamed:(nonnull UNNotificationSoundName)name API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(watchos, tvos);
+ (nonnull instancetype)criticalSoundNamed:(nonnull UNNotificationSoundName)name withAudioVolume:(float)volume API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(watchos, tvos);
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
