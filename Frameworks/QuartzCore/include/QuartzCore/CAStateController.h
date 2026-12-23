#import <Foundation/Foundation.h>
#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

@class CAState, CAStateController;

/// One change that a state makes. This class makes none; its subclasses do.
@interface CAStateElement : NSObject <NSCopying>
/// The layer that is changed. The element doesn't keep it alive.
@property (nonatomic, weak, nullable) CALayer *target;
/// For an element that takes a change back, the element that made the change.
@property (nonatomic, strong, nullable) CAStateElement *source;
/// The key path that is changed.
@property (nonatomic, readonly, copy, nullable) NSString *keyPath;
/// The name of the target.
@property (nonatomic, readonly, copy, nullable) NSString *targetName;
/// Changes the target, and adds an element that takes the change back to a state.
- (void)apply:(nullable CAState *)undo;
/// Whether the element changes the same thing as another.
- (BOOL)matches:(CAStateElement *)element;
@end

/// Sets the value at a key path.
@interface CAStateSetValue : CAStateElement
/// Makes an element that changes nothing yet.
- (instancetype)init;
@property (nonatomic, copy, nullable) NSString *keyPath;
/// The value to set.
@property (nonatomic, strong, nullable) id value;
@end

/// Adds an object to the array at a key path.
@interface CAStateAddElement : CAStateElement
/// Makes an element that changes nothing yet.
- (instancetype)init;
@property (nonatomic, copy, nullable) NSString *keyPath;
/// The object to add.
@property (nonatomic, strong, nullable) id object;
/// The object it is added before. Without one it is added at the end.
@property (nonatomic, strong, nullable) id beforeObject;
@end

/// Removes an object from the array at a key path.
@interface CAStateRemoveElement : CAStateElement
/// Makes an element that changes nothing yet.
- (instancetype)init;
@property (nonatomic, copy, nullable) NSString *keyPath;
/// The object to remove.
@property (nonatomic, strong, nullable) id object;
@end

/// A named set of changes to a layer and the layers in it.
@interface CAState : NSObject <NSCopying>
/// What the state is called.
@property (nonatomic, copy, nullable) NSString *name;
/// The name of the state whose changes are made before this one's.
@property (nonatomic, copy, nullable) NSString *basedOn;
/// A switch for editors. A state is set whatever it says.
@property (getter=isEnabled) BOOL enabled;
/// Whether a layer starts in this state.
@property (getter=isInitial) BOOL initial;
/// Another switch for editors.
@property (nonatomic, getter=isLocked) BOOL locked;
/// The delays before the next and the previous state, which nothing here acts on.
@property double nextDelay;
@property double previousDelay;
/// The changes, in the order in which they are made.
@property (nonatomic, copy, nullable) NSArray<CAStateElement *> *elements;
/// Adds a change after the others.
- (void)addElement:(CAStateElement *)element;
/// Removes a change.
- (void)removeElement:(nullable CAStateElement *)element;
@end

/// What hears from a controller.
@protocol CAStateControllerDelegate <NSObject>
@optional
/// A layer is now in another state, or in none.
- (void)stateController:(CAStateController *)controller didSetStateOfLayer:(CALayer *)layer;
@end

/// Puts layers into their states. The changes of a layer's state are taken back before the next one's are made.
@interface CAStateController : NSObject
/// Makes a controller for a tree of layers.
- (instancetype)initWithLayer:(nullable CALayer *)layer;
/// The layer at the top of the tree.
@property (nullable, readonly) CALayer *layer;
/// What is told of new states.
@property (weak, nullable) id<CAStateControllerDelegate> delegate;
/// The state a layer is in.
- (nullable CAState *)stateOfLayer:(CALayer *)layer;
/// Puts a layer into one of its states, or into none.
- (void)setState:(nullable CAState *)state ofLayer:(CALayer *)layer;
/// As above; the changes are made at once at any speed.
- (void)setState:(nullable CAState *)state ofLayer:(CALayer *)layer transitionSpeed:(float)speed;
/// Puts a layer, and every layer in it, into its initial state, or into none.
- (void)setInitialStatesOfLayer:(CALayer *)layer;
/// As above; the changes are made at once at any speed.
- (void)setInitialStatesOfLayer:(CALayer *)layer transitionSpeed:(float)speed;
/// Takes every layer out of its state, and returns what restores them.
- (nullable id)removeAllStateChanges;
/// Puts the layers back into the states that `removeAllStateChanges` took them out of.
- (void)restoreStateChanges:(nullable id)changes;
@end

/// A layer's states.
@interface CALayer (CAStates)
/// The states the layer can be in.
@property (copy, nullable) NSArray<CAState *> *states;
/// The first state with a name.
- (nullable CAState *)stateWithName:(NSString *)name;
/// Adds a state after the others.
- (void)addState:(CAState *)state;
/// Removes a state.
- (void)removeState:(CAState *)state;
/// A state, and those based on it.
- (NSSet<CAState *> *)dependentStatesOfState:(CAState *)state;
@end

NS_ASSUME_NONNULL_END
