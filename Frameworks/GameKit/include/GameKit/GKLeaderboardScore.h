#pragma once
#include <os/availability.h>

@class GKPlayer;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0))
@interface GKLeaderboardScore : NSObject
@property (nonatomic, strong) GKPlayer * _Nonnull player;
@property (assign, nonatomic) NSInteger value;
@property (assign, nonatomic) NSUInteger context;
@property (nonatomic, strong) NSString * _Nonnull leaderboardID;
@end

#ifdef __cplusplus
}
#endif
