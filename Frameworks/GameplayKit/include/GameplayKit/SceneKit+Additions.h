#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKit.h>
#import <GameplayKit/GKEntity.h>
#import <GameplayKit/GKScene.h>

/// The entity that a node stands for.
@interface SCNNode(GameplayKit)
/// The entity that the node stands for.
@property (nonatomic, weak) GKEntity *entity API_AVAILABLE(macos(10.13));
@end

/// SceneKit scenes can be the root of a scene.
@interface SCNScene(GameplayKit) <GKSceneRootNodeType>
@end
