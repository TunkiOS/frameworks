#pragma once
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
@class SKAction, SKScene, SKTexture, SKPhysicsBody, SKFieldNode;
@class SKReachConstraints, SKConstraint, SKAttributeValue, SKWarpGeometry;
@protocol UIFocusItem;
/// How the colors a node draws are combined with the colors already drawn behind it.
typedef NS_ENUM(NSInteger, SKBlendMode) {
    /// Ordinary see-through drawing: the node covers what is behind it in proportion to its alpha.
    SKBlendModeAlpha         = 0,
    /// The node's color is added to what is behind, which only brightens; suited to light and glow.
    SKBlendModeAdd           = 1,
    /// The node's color is taken away from what is behind, which only darkens.
    SKBlendModeSubtract      = 2,
    /// The two colors are multiplied, which darkens like a filter laid over the scene.
    SKBlendModeMultiply      = 3,
    /// The two colors are multiplied and the result doubled, so middle grey leaves the scene unchanged.
    SKBlendModeMultiplyX2    = 4,
    /// The inverses of the two colors are multiplied and inverted back, which only lightens.
    SKBlendModeScreen        = 5,
    /// The node's color, alpha included, replaces what is behind it.
    SKBlendModeReplace       = 6,
    /// Like multiply, with the effect weakened where the node is transparent.
    SKBlendModeMultiplyAlpha = 7
} NS_ENUM_AVAILABLE(10_9, 7_0);
/// How a node takes part in moving focus with a remote or keyboard, on platforms that have it.
typedef NS_ENUM(NSInteger, SKNodeFocusBehavior) {
    /// Focus passes the node by.
    SKNodeFocusBehaviorNone = 0,
    /// The node cannot take focus, and nodes it covers cannot either.
    SKNodeFocusBehaviorOccluding,
    /// The node can take focus.
    SKNodeFocusBehaviorFocusable
} API_AVAILABLE(ios(11.0), tvos(11.0), watchos(9.0)) API_UNAVAILABLE(macos);
#if TARGET_OS_IPHONE
#if SKVIEW_AVAILABLE
/// The building block of a scene: a node has a place, rotation, scale and transparency relative to its parent, a list of children drawn with it, the actions it runs, and optionally a physics body. A plain node draws nothing itself.
/// See https://developer.apple.com/documentation/spritekit/sknode
SK_EXPORT @interface SKNode : UIResponder <NSCopying, NSSecureCoding, UIFocusItem, UIFocusItemContainer, UICoordinateSpace>
#else
/// The building block of a scene: a node has a place, rotation, scale and transparency relative to its parent, a list of children drawn with it, the actions it runs, and optionally a physics body. A plain node draws nothing itself.
/// See https://developer.apple.com/documentation/spritekit/sknode
SK_EXPORT @interface SKNode : NSObject <NSCopying, NSSecureCoding>
#endif
#else
/// The building block of a scene: a node has a place, rotation, scale and transparency relative to its parent, a list of children drawn with it, the actions it runs, and optionally a physics body. A plain node draws nothing itself.
/// See https://developer.apple.com/documentation/spritekit/sknode
SK_EXPORT @interface SKNode : NSResponder <NSCopying, NSSecureCoding>
#endif
/// Makes a node at the origin with no children, unscaled, unrotated and opaque.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Restores a node from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Class form of `init`.
+ (instancetype)node;
/// Loads the node tree of the `.sks` file with this name in the app's resources; the root is made of the receiving class when the file's root is of a kind it descends from. Nil if the file is missing or cannot be read.
+ (nullable instancetype)nodeWithFileNamed:(NSString*)filename;
/// Like `nodeWithFileNamed:`, reporting why loading failed through the error. Ours does not yet limit loading to the listed classes.
+ (nullable instancetype)nodeWithFileNamed:(NSString *)filename securelyWithClasses:(NSSet<Class> *)classes andError:(NSError **)error API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0));
/// The rectangle the node's own content covers, in its parent's coordinates, without its children. Empty for a node that draws nothing.
@property (nonatomic, readonly) CGRect frame;
/// The rectangle that covers the node's content and that of everything under it, in the parent's coordinates.
- (CGRect)calculateAccumulatedFrame;
/// Where the node's origin is in its parent's coordinates.
@property (nonatomic) CGPoint position;
/// The node's height above its parent for drawing order: higher values are drawn in front. Children add their value to the parent's.
@property (nonatomic) CGFloat zPosition;
/// How far the node is turned, in radians; positive turns counterclockwise.
@property (nonatomic) CGFloat zRotation;
/// How much the node and its children are stretched along x; 1 leaves them as they are, negative values mirror them.
@property (nonatomic) CGFloat xScale;
/// How much the node and its children are stretched along y; 1 leaves them as they are, negative values mirror them.
@property (nonatomic) CGFloat yScale;
/// How fast time passes for the node's actions and its children's, relative to its parent: 2 is twice as fast, 0 stops them.
@property (nonatomic) CGFloat speed;
/// How opaque the node and its children are, from 0 (invisible) to 1; multiplied with the parent's.
@property (nonatomic) CGFloat alpha;
/// Whether the node's actions, and its children's, are held where they are until it is unpaused.
@property (nonatomic, getter = isPaused) BOOL paused;
/// Whether the node and its children are left out of drawing. Their actions still run.
@property (nonatomic, getter = isHidden) BOOL hidden;
/// Whether the node is sent touch or mouse events that land on it; NO by default, so they reach the scene instead.
@property (nonatomic, getter=isUserInteractionEnabled) BOOL userInteractionEnabled;
/// How the node takes part in focus movement; none by default.
@property (nonatomic) SKNodeFocusBehavior focusBehavior API_AVAILABLE(ios(11.0), tvos(11.0), watchos(9.0)) API_UNAVAILABLE(macos);
/// The node this one is a child of, or nil.
@property (nonatomic, readonly, nullable) SKNode *parent;
/// The node's children, in drawing order among equal z positions.
@property (nonatomic, readonly) NSArray<SKNode*> *children;
/// A name for finding the node with `childNodeWithName:` and the other searches.
@property (nonatomic, copy, nullable) NSString *name;
/// The scene at the top of the node's tree, or nil if the tree has no scene at its root.
@property (nonatomic, readonly, nullable) SKScene* scene;
/// The body that lets physics move the node, or nil to leave the node out of the simulation.
@property (nonatomic, retain, nullable) SKPhysicsBody *physicsBody;
/// A dictionary the program can use to keep its own data with the node. Values from a loaded scene file appear here.
@property (nonatomic, retain, nullable) NSMutableDictionary *userData;
/// The angles the node may turn to when a reach action bends the chain of nodes it is part of.
@property (nonatomic, copy, nullable) SKReachConstraints *reachConstraints;
/// Rules applied to the node's position and rotation each frame after actions and physics, in list order.
@property (nonatomic, copy, nullable) NSArray<SKConstraint*> *constraints;
/// Shader attribute values by name. Deprecated in the SDK for plain nodes; the drawing subclasses have their own.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues NS_DEPRECATED(10_12, 10_12, 10_0, 10_0);
/// The shader attribute value of that name, or nil.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key NS_DEPRECATED(10_12, 10_12, 10_0, 10_0);
/// Sets the shader attribute value of that name.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) NS_DEPRECATED(10_12, 10_12, 10_0, 10_0);
/// Sets the x and y scales to the same value.
- (void)setScale:(CGFloat)scale;
/// Adds a node as the last child. Raises an exception if the node already has a parent.
- (void)addChild:(SKNode *)node;
/// Adds a node as a child at the index in the list; an index out of range is clamped. Raises an exception if the node already has a parent.
- (void)insertChild:(SKNode *)node atIndex:(NSInteger)index;
/// Removes those of the listed nodes that are children of this node.
- (void)removeChildrenInArray:(NSArray<SKNode*> *)nodes;
/// Removes all the node's children.
- (void)removeAllChildren;
/// Takes the node out of its parent's children.
- (void)removeFromParent;
/// Moves the node under a new parent, changing its position so it stays at the same place in the scene.
- (void)moveToParent:(SKNode *)parent API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// The first node that a name search finds, or nil. A plain name searches the children only; `/` separates path levels, `//` searches the whole tree, `..` goes to the parent and `*` matches any characters.
- (nullable SKNode *)childNodeWithName:(NSString *)name;
/// Calls the block with each node a name search finds; set `*stop` to YES to end early.
- (void)enumerateChildNodesWithName:(NSString *)name usingBlock:(void (^)(SKNode *node, BOOL *stop))block;
/// Every node a name search finds, as an array; lets `node[@"//name"]` be written.
- (NSArray<SKNode*> *)objectForKeyedSubscript:(NSString *)name API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Whether the given node is this node or one of its ancestors.
- (BOOL)inParentHierarchy:(SKNode *)parent;
/// Starts the action on the node. One action object may run on several nodes at once.
- (void)runAction:(SKAction *)action;
/// Starts the action and calls the block once it has finished; the block is not called if the action is removed first.
- (void)runAction:(SKAction *)action completion:(void (^)(void))block;
/// Starts the action under a key; an action already running under that key is removed first.
- (void)runAction:(SKAction *)action withKey:(NSString *)key;
/// Whether any action is running on the node.
- (BOOL)hasActions;
/// The action running under the key, or nil.
- (nullable SKAction *)actionForKey:(NSString *)key;
/// Stops and removes the action running under the key; what it changed so far stays changed.
- (void)removeActionForKey:(NSString *)key;
/// Stops and removes every action running on the node.
- (void)removeAllActions;
/// Whether a point, in the parent's coordinates, is inside the node's accumulated frame.
- (BOOL)containsPoint:(CGPoint)p;
/// The frontmost visible node under this one at a point in this node's coordinates, or this node itself when there is none.
- (SKNode *)nodeAtPoint:(CGPoint)p;
/// Every visible node under this one that contains a point in this node's coordinates, frontmost first. Hidden and fully transparent nodes are skipped with their children.
- (NSArray<SKNode*> *)nodesAtPoint:(CGPoint)p;
/// Maps a point from another node's coordinates to this node's. Both must be in the same tree.
- (CGPoint)convertPoint:(CGPoint)point fromNode:(SKNode *)node;
/// Maps a point from this node's coordinates to another node's. Both must be in the same tree.
- (CGPoint)convertPoint:(CGPoint)point toNode:(SKNode *)node;
/// Whether the two nodes' own frames, without children, overlap. A node that draws nothing overlaps nothing; hidden nodes still count.
- (BOOL)intersectsNode:(SKNode *)node;
/// Whether the two nodes are alike. Ours compares identity only, so it is YES just for the same node.
- (BOOL)isEqualToNode:(SKNode *)node;
@end
#if TARGET_OS_IPHONE
#if __has_include(<UIKit/UITouch.h>)
/// Helpers that give a touch's place in a node's coordinates.
@interface UITouch (SKNodeTouches)
/// Where the touch is, in the node's coordinates. Not implemented yet: returns the zero point.
- (CGPoint)locationInNode:(SKNode *)node;
/// Where the touch was before its last move, in the node's coordinates. Not implemented yet: returns the zero point.
- (CGPoint)previousLocationInNode:(SKNode *)node;
@end
#endif
#else
/// A helper that gives a mouse event's place in a node's coordinates.
@interface NSEvent (SKNodeEvent)
/// Where the event happened, in the node's coordinates. Not implemented yet: returns the zero point.
- (CGPoint)locationInNode:(SKNode *)node;
@end
#endif
NS_ASSUME_NONNULL_END
