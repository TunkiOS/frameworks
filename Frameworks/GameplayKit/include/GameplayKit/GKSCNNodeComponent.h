#pragma once
#include <os/availability.h>
#import <GameplayKit/GKComponent.h>
#import <GameplayKit/GKAgent.h>

@class SCNNode;

#ifdef __cplusplus
extern "C" {
#endif

/// Connects an entity with a SceneKit node. As the delegate of an agent it keeps both in the same place.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13))
@interface GKSCNNodeComponent : GKComponent <GKAgentDelegate>
/// Makes a component for a node.
+ (nonnull instancetype)componentWithNode:(nonnull SCNNode *)node;
/// Makes a component for a node.
- (nonnull instancetype)initWithNode:(nonnull SCNNode *)node;
/// The node.
@property (readonly, nonatomic) SCNNode * _Nonnull node;
@end

#ifdef __cplusplus
}
#endif
