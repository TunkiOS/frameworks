#pragma once
#include <os/availability.h>
#import <GameplayKit/GKComponent.h>
#import <GameplayKit/GKAgent.h>

@class SKNode;

#ifdef __cplusplus
extern "C" {
#endif

/// Connects an entity with a SpriteKit node. As the delegate of an agent it keeps both in the same place.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKSKNodeComponent : GKComponent <GKAgentDelegate>
/// Makes a component for a node.
+ (nonnull instancetype)componentWithNode:(nonnull SKNode *)node;
/// Makes a component for a node.
- (nonnull instancetype)initWithNode:(nonnull SKNode *)node;
/// The node. It gets the entity of the component.
@property (nonatomic, strong) SKNode * _Nonnull node;
@end

#ifdef __cplusplus
}
#endif
