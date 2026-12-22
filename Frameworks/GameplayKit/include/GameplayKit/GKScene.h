#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

@class GKEntity;
@class GKGraph;

@protocol GKSceneRootNodeType <NSObject>
@end

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKScene : NSObject <NSCopying, NSSecureCoding>
+ (nullable instancetype)sceneWithFileNamed:(nonnull NSString *)filename;
+ (nullable instancetype)sceneWithFileNamed:(nonnull NSString *)filename rootNode:(nonnull id<GKSceneRootNodeType>)rootNode;
@property (readonly, nonatomic) NSArray<GKEntity *> * _Nonnull entities;
@property (nonatomic, nullable) id<GKSceneRootNodeType> rootNode;
@property (readonly, nonatomic) NSDictionary<NSString *,GKGraph *> * _Nonnull graphs;
- (void)addEntity:(nonnull GKEntity *)entity;
- (void)removeEntity:(nonnull GKEntity *)entity;
- (void)addGraph:(nonnull GKGraph *)graph name:(nonnull NSString *)name;
- (void)removeGraph:(nonnull NSString *)name;
@end

#ifdef __cplusplus
}
#endif
