#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKit.h>
#import <GameplayKit/GKEntity.h>
#import <GameplayKit/GKScene.h>

@interface SCNNode(GameplayKit)
@property (nonatomic, weak) GKEntity *entity API_AVAILABLE(macos(10.13));
@end

@interface SCNScene(GameplayKit) <GKSceneRootNodeType>
@end
