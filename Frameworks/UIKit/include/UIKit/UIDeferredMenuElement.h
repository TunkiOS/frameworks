#import <Foundation/Foundation.h>
#import <UIKit/UIMenuElement.h>
#import <UIKit/UIResponder.h>

NS_ASSUME_NONNULL_BEGIN

/// The name of a deferred element that the focused responder fills.
typedef NSString *UIDeferredMenuElementIdentifier NS_SWIFT_NAME(UIDeferredMenuElement.Identifier) NS_TYPED_EXTENSIBLE_ENUM API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos);

/// A placeholder in a menu whose elements a block gives when the menu is
/// shown, kept for later showings unless the element is uncached.
API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIDeferredMenuElement : UIMenuElement
/// The name of an element the focused responder fills; nil for one made with a block.
@property (nonatomic, copy, readonly) UIDeferredMenuElementIdentifier identifier API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos);
/// Gives the element its block, caching and identifier; the factories call it.
- (void)_compatConfigureWithProvider:(nullable void (^)(void (^completion)(NSArray<UIMenuElement *> *elements)))elementProvider caches:(BOOL)caches identifier:(UIDeferredMenuElementIdentifier)identifier usesFocus:(BOOL)usesFocus;
/// Asks for the elements (from the cache when the element keeps them) and
/// hands them to the block; a platform layer calls it as it shows the menu.
- (void)_compatLoadElements:(void (^)(NSArray<UIMenuElement *> *elements))completion;
/// Whether the elements were given and kept.
@property (nonatomic, readonly) BOOL _compatHasCachedElements;
@end

/// The ways a deferred element is made.
@interface UIDeferredMenuElement (UIDeferredMenuElementFactories)
/// An element whose block runs once, the first time the menu is shown, and
/// hands its elements to the completion block.
+ (instancetype)elementWithProvider:(void (^)(void (^completion)(NSArray<UIMenuElement *> *elements)))elementProvider NS_SWIFT_NAME(init(_:)) API_AVAILABLE(ios(14.0), macCatalyst(14.0));
/// An element whose block runs every time the menu is shown.
+ (instancetype)elementWithUncachedProvider:(void (^)(void (^completion)(NSArray<UIMenuElement *> *elements)))elementProvider NS_SWIFT_NAME(uncached(_:)) API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);
/// An element filled by the first responder along the focused chain that
/// gives a provider for the identifier.
+ (instancetype)elementUsingFocusWithIdentifier:(UIDeferredMenuElementIdentifier)identifier shouldCacheItems:(BOOL)shouldCacheItems API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(usingFocus(identifier:shouldCacheItems:));

@end

/// A block a responder gives to fill a focus-based deferred element.
API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIDeferredMenuElement.Provider) NS_SWIFT_UI_ACTOR
@interface UIDeferredMenuElementProvider : NSObject
/// Makes a provider over a block; the factory calls it.
- (instancetype)initForCompatBlock:(void (^)(void (^completion)(NSArray<UIMenuElement *> *elements)))elementProvider NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatBlock:));
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// How a provider is made.
@interface UIDeferredMenuElementProvider (UIDeferredMenuElementProviderFactories)
/// A provider over a block that hands its elements to the completion block.
+ (instancetype)providerWithElementProvider:(void (^)(void (^completion)(NSArray<UIMenuElement *> *elements)))elementProvider NS_SWIFT_NAME(init(_:)) API_AVAILABLE(ios(26.0), macCatalyst(26.0));
@end

/// The providers a responder gives for focus-based deferred elements.
@interface UIResponder (UIDeferredMenuElement)
/// The provider that fills a focus-based deferred element; nil to leave it to
/// the next responder. A plain responder gives none.
- (nullable UIDeferredMenuElementProvider *)providerForDeferredMenuElement:(UIDeferredMenuElement *)deferredElement API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(provider(for:));
@end

NS_ASSUME_NONNULL_END
