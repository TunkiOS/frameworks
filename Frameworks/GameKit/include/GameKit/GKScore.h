#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKLeaderboard.h>

@class GKPlayer;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(4.1, 14.0), tvos(9.0, 14.0), macos(10.8, 11.0), visionos(1.0, 1.0), watchos(3.0, 7.0))
@interface GKScore : NSObject <NSCoding, NSSecureCoding>
- (nonnull instancetype)initWithLeaderboardIdentifier:(nonnull NSString *)identifier;
- (nonnull instancetype)initWithLeaderboardIdentifier:(nonnull NSString *)identifier player:(nonnull GKPlayer *)player API_DEPRECATED("No longer supported.", ios(8.0, 14.0), macos(10.10, 11.0), tvos(9.0, 14.0), visionos(1.0, 1.0), watchos(3.0, 7.0));
@property (assign, atomic) int64_t value;
@property (readonly, copy, atomic, nullable) NSString *formattedValue;
@property (copy, atomic) NSString * _Nonnull leaderboardIdentifier API_DEPRECATED("No longer supported.", ios(7.0, 14.0), macos(10.10, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0), visionos(1.0, 1.0));
@property (assign, atomic) uint64_t context API_DEPRECATED("No longer supported.", ios(5.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0), visionos(1.0, 1.0));
@property (readonly, retain, atomic) NSDate * _Nonnull date;
@property (readonly, retain, atomic, nullable) GKPlayer *player API_DEPRECATED("No longer supported.", ios(8.0, 14.0), macos(10.10, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0), visionos(1.0, 1.0));
@property (readonly, assign, atomic) NSInteger rank;
@property (assign, nonatomic) BOOL shouldSetDefaultLeaderboard API_DEPRECATED("No longer supported.", ios(5.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0), visionos(1.0, 1.0));
+ (void)reportScores:(nonnull NSArray<GKScore *> *)scores withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(6.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), visionos(1.0, 1.0), watchos(3.0, 7.0));
@end

@interface GKScore(Deprecated)
- (void)reportScoreWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
- (nonnull instancetype)initWithCategory:(nullable NSString *)category API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
@property (copy, atomic, nullable) NSString *category API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos);
@end

API_UNAVAILABLE(tvos)
@interface GKScore(Obsoleted)
- (nullable instancetype)initWithLeaderboardIdentifier:(nonnull NSString *)identifier forPlayer:(nonnull NSString *)playerID API_DEPRECATED("No longer supported.", ios(7.0, 8.0), macos(10.9, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
@property (readonly, retain, atomic, nullable) NSString *playerID API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
