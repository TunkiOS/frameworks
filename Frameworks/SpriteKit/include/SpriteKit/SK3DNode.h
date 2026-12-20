#pragma once
#import <SpriteKit/SKSpriteNode.h>
#import <SpriteKit/SpriteKitBase.h>
@class SCNScene;
@class SCNNode;
@class SCNHitTestResult;
NS_ASSUME_NONNULL_BEGIN
NS_CLASS_AVAILABLE(10_10, 8_0)
/// The sk3 d node class.
SK_EXPORT @interface SK3DNode : SKNode
/// Instance method: init with viewport size.
- (instancetype)initWithViewportSize:(CGSize)viewportSize NS_DESIGNATED_INITIALIZER;
/// Instance method: init with coder.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Class method: node with viewport size.
+ (instancetype)nodeWithViewportSize:(CGSize)viewportSize;
/// The viewport size.
@property CGSize viewportSize;
/// The scn scene.
@property (nonatomic, retain, nullable) SCNScene *scnScene;
/// The scene time.
@property(nonatomic) NSTimeInterval sceneTime;
/// Instance method: hit test options.
- (NSArray<SCNHitTestResult *> *)hitTest:(CGPoint)point options:(nullable NSDictionary<NSString *, id> *)options;
/// Instance method: project point.
- (vector_float3)projectPoint:(vector_float3)point;
/// Instance method: unproject point.
- (vector_float3)unprojectPoint:(vector_float3)point;
/// Whether it is playing.
@property(getter=isPlaying) BOOL playing;
/// Whether loops.
@property(nonatomic) BOOL loops;
/// The point of view.
@property(nonatomic, retain, nullable) SCNNode *pointOfView;
/// Whether autoenables default lighting.
@property(nonatomic) BOOL autoenablesDefaultLighting;
@end
NS_ASSUME_NONNULL_END
