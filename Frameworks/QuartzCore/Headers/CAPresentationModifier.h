#import <Foundation/Foundation.h>
#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

@class CAPresentationModifierGroup;

/// A value for one of a layer's key paths that shows in how the layer
/// presents, in place of its own value or added to it, while the modifier is
/// on the layer. The layer's model keeps its values. A value set shows at
/// once, or, when the modifier is in a group, when the group is flushed.
@interface CAPresentationModifier : NSObject

- (instancetype)init NS_UNAVAILABLE;
/// Makes a modifier that shows at once.
- (instancetype)initWithKeyPath:(NSString *)keyPath initialValue:(nullable id)initialValue additive:(BOOL)additive;
/// Makes a modifier that shows when its group is flushed.
- (instancetype)initWithKeyPath:(NSString *)keyPath initialValue:(nullable id)initialValue additive:(BOOL)additive group:(nullable CAPresentationModifierGroup *)group;
/// Makes a modifier in a group; the velocity and frame rate are accepted and not used.
- (instancetype)initWithKeyPath:(NSString *)keyPath initialValue:(nullable id)initialValue initialVelocity:(nullable id)initialVelocity additive:(BOOL)additive preferredFrameRateRangeMaximum:(NSInteger)maximum group:(nullable CAPresentationModifierGroup *)group NS_DESIGNATED_INITIALIZER;

/// The layer's key path the value is for.
@property (readonly, copy) NSString *keyPath;
/// Whether the modifier takes part in presenting; yes at first.
@property (getter=isEnabled) BOOL enabled;
/// Whether the value is added to the layer's own.
@property (readonly) BOOL additive;
/// The group the modifier is in.
@property (nullable, readonly) CAPresentationModifierGroup *group;
/// The value last set.
@property (nullable, readonly) id value;

/// Sets the value to show.
- (void)setValue:(nullable id)value;
/// Sets the value to show; the velocity is accepted and not used.
- (void)setValue:(nullable id)value velocity:(nullable id)velocity;

@end

/// Modifiers whose values show together when the group is flushed.
@interface CAPresentationModifierGroup : NSObject

- (instancetype)init NS_UNAVAILABLE;
/// Makes an empty group.
+ (CAPresentationModifierGroup *)groupWithCapacity:(NSUInteger)capacity NS_SWIFT_NAME(group(capacity:));

/// How many modifiers are in the group.
@property (readonly) NSUInteger count;
/// How many the group was made to hold.
@property (readonly) NSUInteger capacity;
/// Whether flushing may wait for the next frame; yes at first.
@property BOOL updatesAsynchronously;

/// Shows the values set on the group's modifiers.
- (void)flush;
/// Shows the values set, for a frame due at a time.
- (void)flushWithTargetTime:(CFTimeInterval)time;
/// Shows the values set.
- (void)flushLocally;
/// Shows the values set, for a frame due at a time.
- (void)flushLocallyWithTargetTime:(CFTimeInterval)time;
/// Shows the values set with the current transaction.
- (void)flushWithTransaction;
/// Shows the values set with the current transaction, for a frame due at a time.
- (void)flushWithTransactionAndTargetTime:(CFTimeInterval)time;

@end

/// Presentation modifiers on a layer.
@interface CALayer (CAPresentationModifierSupport)

/// Puts a modifier on the layer.
- (void)addPresentationModifier:(CAPresentationModifier *)modifier;
/// Takes a modifier off the layer.
- (void)removePresentationModifier:(CAPresentationModifier *)modifier;

@end

NS_ASSUME_NONNULL_END
