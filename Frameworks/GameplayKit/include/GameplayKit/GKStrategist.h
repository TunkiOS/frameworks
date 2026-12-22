#pragma once
#include <os/availability.h>
#import <GameplayKit/GKGameModel.h>
#import <GameplayKit/GKRandomSource.h>

/// Something that finds good moves in a game.
@protocol GKStrategist <NSObject>
/// The position to find a move in.
@property (retain, nonatomic, nullable) id<GKGameModel> gameModel;
/// What decides between moves that are as good.
@property (retain, nonatomic, nullable) id<GKRandom> randomSource;
/// The best move of the player whose turn it is, or nil if there is none.
- (nullable id<GKGameModelUpdate>)bestMoveForActivePlayer;
@end
