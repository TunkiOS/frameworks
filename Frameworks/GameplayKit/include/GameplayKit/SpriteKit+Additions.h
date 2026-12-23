#pragma once
#include <os/availability.h>
#import <SpriteKit/SpriteKit.h>
#import <GameplayKit/GKEntity.h>
#import <GameplayKit/GKNoiseMap.h>
#import <GameplayKit/GKObstacle.h>
#import <GameplayKit/GKScene.h>

/// Obstacles that follow the shapes of nodes, and the entity that a node stands for.
@interface SKNode(GameplayKit)
/// Obstacles around the parts of sprites' images that aren't clear. The accuracy is from 0 to 1.
+ (nonnull NSArray<GKPolygonObstacle *> *)obstaclesFromSpriteTextures:(nonnull NSArray<SKNode *> *)sprites accuracy:(float)accuracy;
/// An obstacle for the rectangle of each node, turned as the node is.
+ (nonnull NSArray<GKPolygonObstacle *> *)obstaclesFromNodeBounds:(nonnull NSArray<SKNode *> *)nodes;
/// An obstacle for the physics body of each node that has one.
+ (nonnull NSArray<GKPolygonObstacle *> *)obstaclesFromNodePhysicsBodies:(nonnull NSArray<SKNode *> *)nodes;
/// The entity that the node stands for.
@property (nonatomic, weak) GKEntity *entity API_AVAILABLE(macos(10.12));
@end

/// SpriteKit scenes can be the root of a scene.
@interface SKScene(GameplayKit) <GKSceneRootNodeType>
@end

/// Tile maps from noise.
@interface SKTileMapNode(GameplayKit)
/// Makes a tile map for each group of a set, one over the other. The first is full, and each next one has tiles where the noise
/// reaches its threshold.
+ (nonnull NSArray<SKTileMapNode *> *)tileMapNodesWithTileSet:(nonnull SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize fromNoiseMap:(nonnull GKNoiseMap *)noiseMap tileTypeNoiseMapThresholds:(nonnull NSArray<NSNumber *> *)thresholds;
@end

/// Images of noise.
@interface SKTexture(GameplayKit)
/// Makes an image with a pixel for each value of a map, in the colors of its noise.
+ (nonnull instancetype)textureWithNoiseMap:(nonnull GKNoiseMap *)noiseMap API_AVAILABLE(macos(10.12));
@end
