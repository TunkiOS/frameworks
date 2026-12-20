#pragma once
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
@class SKAction, SKScene, SKTexture, SKPhysicsBody, SKFieldNode;
@class SKReachConstraints, SKConstraint, SKAttributeValue, SKWarpGeometry;
@protocol UIFocusItem;
/// How a node's pixels are combined with what is already drawn beneath it.
typedef NS_ENUM(NSInteger, SKBlendMode) {
    /// Standard alpha blending; the source color is weighted by its alpha.
    SKBlendModeAlpha         = 0,
    /// Adds the source color to the destination, brightening the result.
    SKBlendModeAdd           = 1,
    /// Subtracts the source color from the destination, darkening the result.
    SKBlendModeSubtract      = 2,
    /// Multiplies source and destination colors, darkening the result.
    SKBlendModeMultiply      = 3,
    /// Multiplies source and destination colors and doubles the product.
    SKBlendModeMultiplyX2    = 4,
    /// Inverts, multiplies and inverts again, lightening the result.
    SKBlendModeScreen        = 5,
    /// Overwrites the destination with the source color, ignoring alpha.
    SKBlendModeReplace       = 6,
    /// Multiplies the destination by the source color, scaled by the source alpha.
    SKBlendModeMultiplyAlpha = 7
} NS_ENUM_AVAILABLE(10_9, 7_0);
/// Describes how a node takes part in focus-based navigation.
typedef NS_ENUM(NSInteger, SKNodeFocusBehavior) {
    /// The node is ignored by focus navigation.
    SKNodeFocusBehaviorNone = 0,
    /// The node cannot take focus but hides focusable nodes behind it.
    SKNodeFocusBehaviorOccluding,
    /// The node can receive focus.
    SKNodeFocusBehaviorFocusable
} API_AVAILABLE(ios(11.0), tvos(11.0), watchos(9.0)) API_UNAVAILABLE(macos);
#if TARGET_OS_IPHONE
#if SKVIEW_AVAILABLE
/// Base class of everything in a scene graph: it carries a transform, children, actions and an optional physics body.
SK_EXPORT @interface SKNode : UIResponder <NSCopying, NSSecureCoding, UIFocusItem, UIFocusItemContainer, UICoordinateSpace>
#else
/// Base class of everything in a scene graph: it carries a transform, children, actions and an optional physics body.
SK_EXPORT @interface SKNode : NSObject <NSCopying, NSSecureCoding>
#endif
#else
/// Base class of everything in a scene graph: it carries a transform, children, actions and an optional physics body.
SK_EXPORT @interface SKNode : NSResponder <NSCopying, NSSecureCoding>
#endif
/// Creates an empty node.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Creates a node from an archive; returns nil if decoding fails.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Creates an empty node.
+ (instancetype)node;
/// Loads a node tree from an archived scene file in the app bundle, or nil if it cannot be read.
+ (nullable instancetype)nodeWithFileNamed:(NSString*)filename;
/// Loads a node tree from an archived file, decoding only the listed classes and reporting failures through the error out-parameter.
+ (nullable instancetype)nodeWithFileNamed:(NSString *)filename securelyWithClasses:(NSSet<Class> *)classes andError:(NSError **)error API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0));
/// The node's bounding rectangle in its parent's coordinate space, ignoring children.
@property (nonatomic, readonly) CGRect frame;
/// Returns the bounding rectangle of this node and all its descendants, in the parent's coordinate space.
- (CGRect)calculateAccumulatedFrame;
/// The node's location in its parent's coordinate system.
@property (nonatomic) CGPoint position;
/// Drawing depth; nodes with larger values are drawn in front of those with smaller ones.
@property (nonatomic) CGFloat zPosition;
/// Rotation around the z axis in radians, counterclockwise.
@property (nonatomic) CGFloat zRotation;
/// Horizontal scale factor applied to the node and its descendants; 1.0 means unscaled.
@property (nonatomic) CGFloat xScale;
/// Vertical scale factor applied to the node and its descendants; 1.0 means unscaled.
@property (nonatomic) CGFloat yScale;
/// Multiplier for how fast actions run on this node and its descendants; 1.0 is normal speed.
@property (nonatomic) CGFloat speed;
/// Opacity of the node and its descendants, from 0.0 (transparent) to 1.0 (opaque).
@property (nonatomic) CGFloat alpha;
/// When YES, actions on this node and its descendants stop running.
@property (nonatomic, getter = isPaused) BOOL paused;
/// When YES, the node and its descendants are not drawn.
@property (nonatomic, getter = isHidden) BOOL hidden;
/// Whether the node receives touch and mouse events.
@property (nonatomic, getter=isUserInteractionEnabled) BOOL userInteractionEnabled;
/// How the node participates in focus navigation.
@property (nonatomic) SKNodeFocusBehavior focusBehavior API_AVAILABLE(ios(11.0), tvos(11.0), watchos(9.0)) API_UNAVAILABLE(macos);
/// The node that contains this one, or nil if it is not in a tree.
@property (nonatomic, readonly, nullable) SKNode *parent;
/// The direct children, in the order they were added.
@property (nonatomic, readonly) NSArray<SKNode*> *children;
/// An optional label used to look the node up by name.
@property (nonatomic, copy, nullable) NSString *name;
/// The scene whose tree contains this node, or nil if it is not in one.
@property (nonatomic, readonly, nullable) SKScene* scene;
/// The physics body that simulates this node, or nil if it is not simulated.
@property (nonatomic, retain, nullable) SKPhysicsBody *physicsBody;
/// A dictionary the app can use to attach its own data to the node.
@property (nonatomic, retain, nullable) NSMutableDictionary *userData;
/// Limits on how far this node's joint can rotate when used by inverse-kinematics reach actions.
@property (nonatomic, copy, nullable) SKReachConstraints *reachConstraints;
/// Constraints applied to the node's transform after actions and physics each frame.
@property (nonatomic, copy, nullable) NSArray<SKConstraint*> *constraints;
/// Values for the custom shader attributes of the node, keyed by attribute name.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues NS_DEPRECATED(10_12, 10_12, 10_0, 10_0);
/// Returns the value stored for the named shader attribute, or nil if there is none.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key NS_DEPRECATED(10_12, 10_12, 10_0, 10_0);
/// Stores a value for the named shader attribute.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) NS_DEPRECATED(10_12, 10_12, 10_0, 10_0);
/// Sets both xScale and yScale to the same factor.
- (void)setScale:(CGFloat)scale;
/// Appends a node to the end of the child list.
- (void)addChild:(SKNode *)node;
/// Inserts a node into the child list at the given index.
- (void)insertChild:(SKNode *)node atIndex:(NSInteger)index;
/// Removes the listed nodes from this node's children.
- (void)removeChildrenInArray:(NSArray<SKNode*> *)nodes;
/// Removes every child from this node.
- (void)removeAllChildren;
/// Detaches this node from its parent.
- (void)removeFromParent;
/// Reparents the node while keeping its position in the scene unchanged.
- (void)moveToParent:(SKNode *)parent API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Returns the first descendant matching the name or path pattern, or nil.
- (nullable SKNode *)childNodeWithName:(NSString *)name;
/// Calls the block for each descendant matching the name pattern; set *stop to YES to end early.
- (void)enumerateChildNodesWithName:(NSString *)name usingBlock:(void (^)(SKNode *node, BOOL *stop))block;
/// Subscript form of name search: returns all descendants matching the name pattern.
- (NSArray<SKNode*> *)objectForKeyedSubscript:(NSString *)name API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Returns whether the given node is this node or one of its ancestors.
- (BOOL)inParentHierarchy:(SKNode *)parent;
/// Starts running an action on this node.
- (void)runAction:(SKAction *)action;
/// Starts running an action and calls the block when it finishes.
- (void)runAction:(SKAction *)action completion:(void (^)(void))block;
/// Starts running an action under a key, replacing any running action with the same key.
- (void)runAction:(SKAction *)action withKey:(NSString *)key;
/// Returns whether the node currently has running actions.
- (BOOL)hasActions;
/// Returns the running action registered under the key, or nil.
- (nullable SKAction *)actionForKey:(NSString *)key;
/// Cancels the running action registered under the key.
- (void)removeActionForKey:(NSString *)key;
/// Cancels every action running on this node.
- (void)removeAllActions;
/// Returns whether a point, given in the parent's coordinates, lies inside the node's frame.
- (BOOL)containsPoint:(CGPoint)p;
/// Returns the deepest visible descendant at the point, or this node if none is deeper.
- (SKNode *)nodeAtPoint:(CGPoint)p;
/// Returns every descendant at the point, plus this node when it contains it.
- (NSArray<SKNode*> *)nodesAtPoint:(CGPoint)p;
/// Converts a point from another node's coordinate space into this node's.
- (CGPoint)convertPoint:(CGPoint)point fromNode:(SKNode *)node;
/// Converts a point from this node's coordinate space into another node's.
- (CGPoint)convertPoint:(CGPoint)point toNode:(SKNode *)node;
/// Returns whether the frames of the two nodes overlap.
- (BOOL)intersectsNode:(SKNode *)node;
/// Returns whether the two nodes are equivalent in type and properties.
- (BOOL)isEqualToNode:(SKNode *)node;
@end
#if TARGET_OS_IPHONE
#if __has_include(<UIKit/UITouch.h>)
/// Adds touch-location conversion into node coordinates.
@interface UITouch (SKNodeTouches)
/// Returns the event's location in the given node's coordinate space.
- (CGPoint)locationInNode:(SKNode *)node;
/// Returns the touch's previous location in the given node's coordinate space.
- (CGPoint)previousLocationInNode:(SKNode *)node;
@end
#endif
#else
/// Adds mouse-location conversion into node coordinates.
@interface NSEvent (SKNodeEvent)
/// Returns the event's location in the given node's coordinate space.
- (CGPoint)locationInNode:(SKNode *)node;
@end
#endif
NS_ASSUME_NONNULL_END
