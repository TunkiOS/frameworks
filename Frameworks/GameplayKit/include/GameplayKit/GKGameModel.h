#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

#ifdef __cplusplus
extern "C" {
#endif

static const NSInteger GKGameModelMaxScore = 1 << 24;
static const NSInteger GKGameModelMinScore = -(1 << 24);

@protocol GKGameModelUpdate <NSObject>
@property (assign, nonatomic) NSInteger value;
@end

@protocol GKGameModelPlayer <NSObject>
@property (readonly, nonatomic) NSInteger playerId;
@end

@protocol GKGameModel <NSObject, NSCopying>
@property (readonly, nonatomic, nullable) NSArray<id<GKGameModelPlayer>> *players;
@property (readonly, nonatomic, nullable) id<GKGameModelPlayer> activePlayer;
- (void)setGameModel:(nonnull id<GKGameModel>)gameModel;
- (nullable NSArray<id<GKGameModelUpdate>> *)gameModelUpdatesForPlayer:(nonnull id<GKGameModelPlayer>)player;
- (void)applyGameModelUpdate:(nonnull id<GKGameModelUpdate>)gameModelUpdate;
@optional
- (NSInteger)scoreForPlayer:(nonnull id<GKGameModelPlayer>)player;
- (BOOL)isWinForPlayer:(nonnull id<GKGameModelPlayer>)player;
- (BOOL)isLossForPlayer:(nonnull id<GKGameModelPlayer>)player;
- (void)unapplyGameModelUpdate:(nonnull id<GKGameModelUpdate>)gameModelUpdate;
@end

#ifdef __cplusplus
}
#endif
