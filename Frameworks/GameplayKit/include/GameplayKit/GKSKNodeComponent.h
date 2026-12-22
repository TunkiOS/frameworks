#pragma once
#include <os/availability.h>
#import <GameplayKit/GKComponent.h>
#import <GameplayKit/GKAgent.h>

@class SKNode;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKSKNodeComponent : GKComponent <GKAgentDelegate>
+ (nonnull instancetype)componentWithNode:(nonnull SKNode *)node;
- (nonnull instancetype)initWithNode:(nonnull SKNode *)node;
@property (nonatomic, strong) SKNode * _Nonnull node;
@end

#ifdef __cplusplus
}
#endif
