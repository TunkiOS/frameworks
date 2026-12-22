#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSAttributeDescription;

NS_ASSUME_NONNULL_BEGIN

/// An object holding edits that are not applied yet, which it can apply or
/// throw away when asked.
@protocol NSEditor <NSObject>
/// Throws the pending edits away.
- (void)discardEditing;
/// Applies the pending edits; whether that worked.
- (BOOL)commitEditing;
/// Applies the pending edits and tells the delegate whether that worked
/// through `-editor:didCommit:contextInfo:`, or the selector given.
- (void)commitEditingWithDelegate:(nullable id)delegate didCommitSelector:(nullable SEL)didCommitSelector contextInfo:(nullable void *)contextInfo;
/// Applies the pending edits; on failure, says why without showing it.
- (BOOL)commitEditingAndReturnError:(NSError **)error NS_SWIFT_NAME(commitEditingWithoutPresentingError());
@end

/// An object that editors tell when they start and stop editing.
@protocol NSEditorRegistration <NSObject>
@optional
/// An editor has edits pending.
- (void)objectDidBeginEditing:(id<NSEditor>)editor;
/// An editor no longer has edits pending.
- (void)objectDidEndEditing:(id<NSEditor>)editor;
@end

/// Bindings: keeping a property of one object equal to a key path of
/// another, in both directions where the receiver can change it.
@interface NSObject (NSKeyValueBindingCreation)

/// Adds a binding name to those the receiving class lists as available.
+ (void)exposeBinding:(NSBindingName)binding;
/// The binding names the receiver lists as available.
@property (readonly, copy) NSArray<NSBindingName> *exposedBindings;
/// The class of the values the binding takes, or nil for one the receiver does not expose.
- (nullable Class)valueClassForBinding:(NSBindingName)binding NS_SWIFT_NAME(valueClassForBinding(_:));
/// Keeps the receiver's binding equal to the key path of the object, with the options given.
- (void)bind:(NSBindingName)binding toObject:(id)observable withKeyPath:(NSString *)keyPath options:(nullable NSDictionary<NSBindingOption, id> *)options;
/// Removes the binding.
- (void)unbind:(NSBindingName)binding;
/// The bound object, key path and options of a binding, or nil when it is not bound.
- (nullable NSDictionary<NSBindingInfoKey, id> *)infoForBinding:(NSBindingName)binding NS_SWIFT_NAME(infoForBinding(_:));
/// Descriptions of the options a binding takes.
- (NSArray<NSAttributeDescription *> *)optionDescriptionsForBinding:(NSBindingName)binding NS_SWIFT_NAME(optionDescriptionsForBinding(_:));

@end

/// Whether the object is one of the markers a controller gives for multiple values, no selection, or a key that does not apply.
extern BOOL NSIsControllerMarker(id _Nullable object) API_UNAVAILABLE(macCatalyst);

NS_ASSUME_NONNULL_END
