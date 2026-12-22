#pragma once
#include <os/availability.h>
#import <SpriteKit/SpriteKit.h>
#import <GameplayKit/GKEntity.h>
#import <GameplayKit/GKNoiseMap.h>
#import <GameplayKit/GKObstacle.h>
#import <GameplayKit/GKScene.h>

@interface SKNode(GameplayKit)
+ (nonnull NSArray<GKPolygonObstacle *> *)obstaclesFromSpriteTextures:(nonnull NSArray<SKNode *> *)sprites accuracy:(float)accuracy;
+ (nonnull NSArray<GKPolygonObstacle *> *)obstaclesFromNodeBounds:(nonnull NSArray<SKNode *> *)nodes;
+ (nonnull NSArray<GKPolygonObstacle *> *)obstaclesFromNodePhysicsBodies:(nonnull NSArray<SKNode *> *)nodes;
@property (nonatomic, weak) GKEntity *entity API_AVAILABLE(macos(10.12));
@end

@interface SKScene(GameplayKit) <GKSceneRootNodeType>
@end

@interface SKTileMapNode(GameplayKit)
+ (nonnull NSArray<SKTileMapNode *> *)tileMapNodesWithTileSet:(nonnull SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize fromNoiseMap:(nonnull GKNoiseMap *)noiseMap tileTypeNoiseMapThresholds:(nonnull NSArray<NSNumber *> *)thresholds;
@end

@interface SKTexture(GameplayKit)
+ (nonnull instancetype)textureWithNoiseMap:(nonnull GKNoiseMap *)noiseMap API_AVAILABLE(macos(10.12));
@end
