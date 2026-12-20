#pragma once
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
@class SKAction, SKScene, SKTexture, SKPhysicsBody, SKFieldNode;
@class SKReachConstraints, SKConstraint, SKAttributeValue, SKWarpGeometry;
@protocol UIFocusItem;
/// A set of related constants.
typedef NS_ENUM(NSInteger, SKBlendMode) {
    /// Blend mode alpha.
    SKBlendModeAlpha         = 0,
    /// Blend mode add.
    SKBlendModeAdd           = 1,
    /// Blend mode subtract.
    SKBlendModeSubtract      = 2,
    /// Blend mode multiply.
    SKBlendModeMultiply      = 3,
    /// Blend mode multiply x2.
    SKBlendModeMultiplyX2    = 4,
    /// Blend mode screen.
    SKBlendModeScreen        = 5,
    /// Blend mode replace.
    SKBlendModeReplace       = 6,
    /// Blend mode multiply alpha.
    SKBlendModeMultiplyAlpha = 7
} NS_ENUM_AVAILABLE(10_9, 7_0);
/// A set of related constants.
typedef NS_ENUM(NSInteger, SKNodeFocusBehavior) {
    /// Node focus behavior none.
    SKNodeFocusBehaviorNone = 0,
    /// Node focus behavior occluding.
    SKNodeFocusBehaviorOccluding,
    /// Node focus behavior focusable.
    SKNodeFocusBehaviorFocusable
} API_AVAILABLE(ios(11.0), tvos(11.0), watchos(9.0)) API_UNAVAILABLE(macos);
#if TARGET_OS_IPHONE
#if SKVIEW_AVAILABLE
/// The node class.
SK_EXPORT @interface SKNode : UIResponder <NSCopying, NSSecureCoding, UIFocusItem, UIFocusItemContainer, UICoordinateSpace>
#else
/// The node class.
SK_EXPORT @interface SKNode : NSObject <NSCopying, NSSecureCoding>
#endif
#else
/// The node class.
SK_EXPORT @interface SKNode : NSResponder <NSCopying, NSSecureCoding>
#endif
/// Instance method: init.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Instance method: init with coder.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Class method: node.
+ (instancetype)node;
/// Class method: node with file named.
+ (nullable instancetype)nodeWithFileNamed:(NSString*)filename;
/// Class method: node with file named securely with classes and error.
+ (nullable instancetype)nodeWithFileNamed:(NSString *)filename securelyWithClasses:(NSSet<Class> *)classes andError:(NSError **)error API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0));
/// The frame (read only).
@property (nonatomic, readonly) CGRect frame;
/// Instance method: calculate accumulated frame.
- (CGRect)calculateAccumulatedFrame;
/// The position.
@property (nonatomic) CGPoint position;
/// The z position.
@property (nonatomic) CGFloat zPosition;
/// The z rotation.
@property (nonatomic) CGFloat zRotation;
/// The x scale.
@property (nonatomic) CGFloat xScale;
/// The y scale.
@property (nonatomic) CGFloat yScale;
/// The speed.
@property (nonatomic) CGFloat speed;
/// The alpha.
@property (nonatomic) CGFloat alpha;
/// Whether it is paused.
@property (nonatomic, getter = isPaused) BOOL paused;
/// Whether it is hidden.
@property (nonatomic, getter = isHidden) BOOL hidden;
/// Whether it is user interaction enabled.
@property (nonatomic, getter=isUserInteractionEnabled) BOOL userInteractionEnabled;
/// The focus behavior.
@property (nonatomic) SKNodeFocusBehavior focusBehavior API_AVAILABLE(ios(11.0), tvos(11.0), watchos(9.0)) API_UNAVAILABLE(macos);
/// The parent (read only).
@property (nonatomic, readonly, nullable) SKNode *parent;
/// The children (read only).
@property (nonatomic, readonly) NSArray<SKNode*> *children;
/// The name.
@property (nonatomic, copy, nullable) NSString *name;
/// The scene (read only).
@property (nonatomic, readonly, nullable) SKScene* scene;
/// The physics body.
@property (nonatomic, retain, nullable) SKPhysicsBody *physicsBody;
/// The user data.
@property (nonatomic, retain, nullable) NSMutableDictionary *userData;
/// The reach constraints.
@property (nonatomic, copy, nullable) SKReachConstraints *reachConstraints;
/// The constraints.
@property (nonatomic, copy, nullable) NSArray<SKConstraint*> *constraints;
/// The attribute values.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues NS_DEPRECATED(10_12, 10_12, 10_0, 10_0);
/// Instance method: value for attribute named.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key NS_DEPRECATED(10_12, 10_12, 10_0, 10_0);
/// Instance method: set value for attribute named for attribute.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) NS_DEPRECATED(10_12, 10_12, 10_0, 10_0);
/// Instance method: set scale.
- (void)setScale:(CGFloat)scale;
/// Instance method: add child.
- (void)addChild:(SKNode *)node;
/// Instance method: insert child at index.
- (void)insertChild:(SKNode *)node atIndex:(NSInteger)index;
/// Instance method: remove children in array.
- (void)removeChildrenInArray:(NSArray<SKNode*> *)nodes;
/// Instance method: remove all children.
- (void)removeAllChildren;
/// Instance method: remove from parent.
- (void)removeFromParent;
/// Instance method: move to parent.
- (void)moveToParent:(SKNode *)parent API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Instance method: child node with name.
- (nullable SKNode *)childNodeWithName:(NSString *)name;
/// Instance method: enumerate child nodes with name using block.
- (void)enumerateChildNodesWithName:(NSString *)name usingBlock:(void (^)(SKNode *node, BOOL *stop))block;
/// Instance method: object for keyed subscript.
- (NSArray<SKNode*> *)objectForKeyedSubscript:(NSString *)name API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Instance method: in parent hierarchy.
- (BOOL)inParentHierarchy:(SKNode *)parent;
/// Instance method: run action.
- (void)runAction:(SKAction *)action;
/// Instance method: run action completion.
- (void)runAction:(SKAction *)action completion:(void (^)(void))block;
/// Instance method: run action with key.
- (void)runAction:(SKAction *)action withKey:(NSString *)key;
/// Instance method: has actions.
- (BOOL)hasActions;
/// Instance method: action for key.
- (nullable SKAction *)actionForKey:(NSString *)key;
/// Instance method: remove action for key.
- (void)removeActionForKey:(NSString *)key;
/// Instance method: remove all actions.
- (void)removeAllActions;
/// Instance method: contains point.
- (BOOL)containsPoint:(CGPoint)p;
/// Instance method: node at point.
- (SKNode *)nodeAtPoint:(CGPoint)p;
/// Instance method: nodes at point.
- (NSArray<SKNode*> *)nodesAtPoint:(CGPoint)p;
/// Instance method: convert point from node.
- (CGPoint)convertPoint:(CGPoint)point fromNode:(SKNode *)node;
/// Instance method: convert point to node.
- (CGPoint)convertPoint:(CGPoint)point toNode:(SKNode *)node;
/// Instance method: intersects node.
- (BOOL)intersectsNode:(SKNode *)node;
/// Instance method: is equal to node.
- (BOOL)isEqualToNode:(SKNode *)node;
@end
#if TARGET_OS_IPHONE
#if __has_include(<UIKit/UITouch.h>)
/// Additions to ui touch class (node touches).
@interface UITouch (SKNodeTouches)
/// Instance method: location in node.
- (CGPoint)locationInNode:(SKNode *)node;
/// Instance method: previous location in node.
- (CGPoint)previousLocationInNode:(SKNode *)node;
@end
#endif
#else
/// Additions to event class (node event).
@interface NSEvent (SKNodeEvent)
/// Instance method: location in node.
- (CGPoint)locationInNode:(SKNode *)node;
@end
#endif
NS_ASSUME_NONNULL_END
