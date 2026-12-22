#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKDefines.h>

@class GKPlayer;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKAchievement : NSObject <NSCoding, NSSecureCoding>
+ (void)loadAchievementsWithCompletionHandler:(void (^ _Nullable)(NSArray<GKAchievement *> * _Nullable __strong, NSError * _Nullable))completionHandler;
+ (void)resetAchievementsWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
- (nonnull instancetype)initWithIdentifier:(nullable NSString *)identifier;
- (nonnull instancetype)initWithIdentifier:(nullable NSString *)identifier player:(nonnull GKPlayer *)player API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
+ (void)reportAchievements:(nonnull NSArray<GKAchievement *> *)achievements withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0));
@property (copy, atomic, nullable) NSString *identifier;
@property (assign, atomic) double percentComplete;
@property (readonly, getter=isCompleted, atomic) BOOL completed;
@property (readonly, copy, atomic) NSDate * _Nonnull lastReportedDate;
@property (assign, atomic) BOOL showsCompletionBanner API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), watchos(3.0), visionos(1.0));
@property (readonly, atomic, strong, nullable) GKPlayer *player API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
@end

@interface GKAchievement(Deprecated)
- (void)reportAchievementWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
@property (readonly, getter=isHidden, assign, atomic) BOOL hidden API_DEPRECATED("No longer supported.", ios(4.1, 6.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
@end

@interface GKAchievement(Obsoleted)
- (nullable instancetype)initWithIdentifier:(nullable NSString *)identifier forPlayer:(nonnull NSString *)playerID API_DEPRECATED("No longer supported.", ios(7.0, 8.0), macos(10.9, 10.10)) API_UNAVAILABLE(tvos);
@property (readonly, copy, atomic, nullable) NSString *playerID API_DEPRECATED("No longer supported.", ios(7.0, 8.0), macos(10.9, 10.10)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
