#pragma once
#include <os/availability.h>
#import <GameplayKit/GKGameModel.h>
#import <GameplayKit/GKRandomSource.h>

@protocol GKStrategist <NSObject>
@property (retain, nonatomic, nullable) id<GKGameModel> gameModel;
@property (retain, nonatomic, nullable) id<GKRandom> randomSource;
- (nullable id<GKGameModelUpdate>)bestMoveForActivePlayer;
@end
