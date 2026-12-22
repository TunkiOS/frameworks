#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSAccessibilityProtocols.h>

@class NSAccessibilityCustomRotorItemResult, NSAccessibilityCustomRotorSearchParameters;
@protocol NSAccessibilityCustomRotorItemSearchDelegate;

NS_ASSUME_NONNULL_BEGIN

/// A way for assistive technology to move through the parts of an element
/// that matter, asking a delegate for the next or previous one.
API_AVAILABLE(macos(10.13))
@interface NSAccessibilityCustomRotor : NSObject
/// A custom rotor with the words the user is shown for it.
- (instancetype)initWithLabel:(NSString *)label
           itemSearchDelegate:(id<NSAccessibilityCustomRotorItemSearchDelegate>)itemSearchDelegate;
/// A rotor of a standard kind, named by its kind.
- (instancetype)initWithRotorType:(NSAccessibilityCustomRotorType)rotorType
               itemSearchDelegate:(id<NSAccessibilityCustomRotorItemSearchDelegate>)itemSearchDelegate;
/// The kind of rotor; setting a standard kind gives it that kind's name.
@property NSAccessibilityCustomRotorType type;
/// The words the user is shown for the rotor.
@property (copy) NSString *label;
/// The object asked for the items; not kept alive by the rotor.
@property (weak) id<NSAccessibilityCustomRotorItemSearchDelegate> itemSearchDelegate;
/// The object that makes elements from the tokens of the results; not kept
/// alive by the rotor.
@property (nullable, weak) id<NSAccessibilityElementLoading> itemLoadingDelegate;
@end

/// What a rotor search starts from and which way it goes.
NS_SWIFT_NAME(NSAccessibilityCustomRotor.SearchParameters) API_AVAILABLE(macos(10.13))
@interface NSAccessibilityCustomRotorSearchParameters : NSObject
/// The item the search starts from; nil to start at an end.
@property (nullable, strong) NSAccessibilityCustomRotorItemResult *currentItem;
/// Which way the search goes.
@property NSAccessibilityCustomRotorSearchDirection searchDirection;
/// Text the items found must match; empty for any.
@property (copy) NSString *filterString;
@end

/// An item a rotor search found.
NS_SWIFT_NAME(NSAccessibilityCustomRotor.ItemResult) API_AVAILABLE(macos(10.13))
@interface NSAccessibilityCustomRotorItemResult : NSObject
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// A result that is an element.
- (instancetype)initWithTargetElement:(id<NSAccessibilityElement>)targetElement NS_DESIGNATED_INITIALIZER;
/// A result that stands for an element not made yet, by a token the
/// rotor's loading delegate turns into one.
- (instancetype)initWithItemLoadingToken:(NSAccessibilityLoadingToken)itemLoadingToken
                             customLabel:(NSString *)customLabel NS_DESIGNATED_INITIALIZER;
/// The element found; not kept alive by the result.
@property (nullable, weak, readonly) id<NSAccessibilityElement> targetElement;
/// The token that stands for the element.
@property (nullable, strong, readonly) NSAccessibilityLoadingToken itemLoadingToken;
/// The part of the element's text found; NSNotFound for the whole element.
@property NSRange targetRange;
/// Words to show for the result in place of the element's own.
@property (nullable, copy) NSString *customLabel;
@end

/// The object a rotor asks for its items.
API_AVAILABLE(macos(10.13))
@protocol NSAccessibilityCustomRotorItemSearchDelegate <NSObject>
@required
/// The item next to the current one in the search's direction, or nil
/// when there is none.
- (nullable NSAccessibilityCustomRotorItemResult *)rotor:(NSAccessibilityCustomRotor *)rotor
                               resultForSearchParameters:(NSAccessibilityCustomRotorSearchParameters *)searchParameters;
@end

NS_ASSUME_NONNULL_END
