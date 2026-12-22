#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The highest score a model may give, which stands for a position that is won.
static const NSInteger GKGameModelMaxScore = 1 << 24;
/// The lowest score a model may give, which stands for a position that is lost.
static const NSInteger GKGameModelMinScore = -(1 << 24);

/// A possible move in a game.
@protocol GKGameModelUpdate <NSObject>
/// How good the move is. A strategist sets it.
@property (assign, nonatomic) NSInteger value;
@end

/// A player of a game.
@protocol GKGameModelPlayer <NSObject>
/// A number that tells players apart.
@property (readonly, nonatomic) NSInteger playerId;
@end

/// The state of a game with turns, for a strategist to try moves on.
@protocol GKGameModel <NSObject, NSCopying>
/// Everyone who plays.
@property (readonly, nonatomic, nullable) NSArray<id<GKGameModelPlayer>> *players;
/// Whose turn it is.
@property (readonly, nonatomic, nullable) id<GKGameModelPlayer> activePlayer;
/// Takes over the state of another model.
- (void)setGameModel:(nonnull id<GKGameModel>)gameModel;
/// The moves that a player can make now, or nil if there are none.
- (nullable NSArray<id<GKGameModelUpdate>> *)gameModelUpdatesForPlayer:(nonnull id<GKGameModelPlayer>)player;
/// Makes a move, which changes the model.
- (void)applyGameModelUpdate:(nonnull id<GKGameModelUpdate>)gameModelUpdate;
@optional
/// How good the position is for a player. Higher is better.
- (NSInteger)scoreForPlayer:(nonnull id<GKGameModelPlayer>)player;
/// Whether a player has won.
- (BOOL)isWinForPlayer:(nonnull id<GKGameModelPlayer>)player;
/// Whether a player has lost.
- (BOOL)isLossForPlayer:(nonnull id<GKGameModelPlayer>)player;
/// Takes back a move.
- (void)unapplyGameModelUpdate:(nonnull id<GKGameModelUpdate>)gameModelUpdate;
@end

#ifdef __cplusplus
}
#endif
