#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class GKPlayer;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0)) __attribute__((swift_name("GKLeaderboard.Entry")))
@interface GKLeaderboardEntry : NSObject
@property (readonly, nonatomic, strong) GKPlayer * _Nonnull player;
@property (readonly, nonatomic) NSInteger rank;
@property (readonly, nonatomic) NSInteger score;
@property (readonly, nonatomic, strong) NSString * _Nonnull formattedScore;
@property (readonly, assign, nonatomic) NSUInteger context;
@property (readonly, nonatomic, strong) NSDate * _Nonnull date;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#else
API_UNAVAILABLE(ios) int (id);
#endif

#ifdef __cplusplus
}
#endif
