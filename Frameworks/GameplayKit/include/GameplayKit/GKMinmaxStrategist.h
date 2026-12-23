#pragma once
#include <os/availability.h>
#import <GameplayKit/GKStrategist.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Finds the best move by trying all of them, and all answers to them, some turns ahead.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKMinmaxStrategist : NSObject <GKStrategist>
/// How many turns to look ahead. It is 1 at first.
@property (assign, nonatomic) NSInteger maxLookAheadDepth;
/// The move that is best for a player if the others play as well as they can, or nil if there is none.
- (nullable id<GKGameModelUpdate>)bestMoveForPlayer:(nonnull id<GKGameModelPlayer>)player;
/// One of a player's best moves, at random.
- (nullable id<GKGameModelUpdate>)randomMoveForPlayer:(nonnull id<GKGameModelPlayer>)player fromNumberOfBestMoves:(NSInteger)numMovesToConsider;
@end

#ifdef __cplusplus
}
#endif
