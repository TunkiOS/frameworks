#pragma once
#include <os/availability.h>
#import <GameplayKit/GKStrategist.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKMinmaxStrategist : NSObject <GKStrategist>
@property (assign, nonatomic) NSInteger maxLookAheadDepth;
- (nullable id<GKGameModelUpdate>)bestMoveForPlayer:(nonnull id<GKGameModelPlayer>)player;
- (nullable id<GKGameModelUpdate>)randomMoveForPlayer:(nonnull id<GKGameModelPlayer>)player fromNumberOfBestMoves:(NSInteger)numMovesToConsider;
@end

#ifdef __cplusplus
}
#endif
