#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// An interface element that can be validated: it has an action and a tag
/// the validator can look at to decide whether the element is usable.
@protocol NSValidatedUserInterfaceItem
/// The action the element sends, or nil.
@property (readonly, nullable) SEL action NS_SWIFT_UI_ACTOR;
/// The number the program gave the element to tell it from others.
@property (readonly) NSInteger tag NS_SWIFT_UI_ACTOR;
@end

/// What an object adopts to say, for each element that would send it an
/// action, whether the action can be performed now.
@protocol NSUserInterfaceValidations
/// Whether the item's action can be performed on this object now.
- (BOOL)validateUserInterfaceItem:(id <NSValidatedUserInterfaceItem>)item NS_SWIFT_NAME(validateUserInterfaceItem(_:)) NS_SWIFT_UI_ACTOR;
@end

NS_ASSUME_NONNULL_END
