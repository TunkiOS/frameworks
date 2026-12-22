#pragma once
#include <os/availability.h>
#import <GameplayKit/GKComponent.h>
#import <GameplayKit/GKAgent.h>

@class SCNNode;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13))
@interface GKSCNNodeComponent : GKComponent <GKAgentDelegate>
+ (nonnull instancetype)componentWithNode:(nonnull SCNNode *)node;
- (nonnull instancetype)initWithNode:(nonnull SCNNode *)node;
@property (readonly, nonatomic) SCNNode * _Nonnull node;
@end

#ifdef __cplusplus
}
#endif
