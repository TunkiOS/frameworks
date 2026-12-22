#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

@class GKEntity;
@class GKGraph;

/// What can be the root of a scene: a SpriteKit or a SceneKit scene.
@protocol GKSceneRootNodeType <NSObject>
@end

#ifdef __cplusplus
extern "C" {
#endif

/// The entities and graphs that go with a SpriteKit or SceneKit scene.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKScene : NSObject <NSCopying, NSSecureCoding>
/// Reads a scene from a file of the main bundle, or returns nil.
+ (nullable instancetype)sceneWithFileNamed:(nonnull NSString *)filename;
/// Reads a scene from a file of the main bundle, and gives it a root.
+ (nullable instancetype)sceneWithFileNamed:(nonnull NSString *)filename rootNode:(nonnull id<GKSceneRootNodeType>)rootNode;
/// The scene's entities.
@property (readonly, nonatomic) NSArray<GKEntity *> * _Nonnull entities;
/// The SpriteKit or SceneKit scene that shows it.
@property (nonatomic, nullable) id<GKSceneRootNodeType> rootNode;
/// The scene's graphs, by name.
@property (readonly, nonatomic) NSDictionary<NSString *,GKGraph *> * _Nonnull graphs;
/// Adds an entity.
- (void)addEntity:(nonnull GKEntity *)entity;
/// Removes an entity.
- (void)removeEntity:(nonnull GKEntity *)entity;
/// Adds a graph with a name, in place of the one that had it.
- (void)addGraph:(nonnull GKGraph *)graph name:(nonnull NSString *)name;
/// Removes the graph with a name.
- (void)removeGraph:(nonnull NSString *)name;
@end

#ifdef __cplusplus
}
#endif
