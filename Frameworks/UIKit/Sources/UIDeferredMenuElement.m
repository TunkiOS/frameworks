#import <UIKit/UIKit.h>

// The factories return instancetype, which Swift imports as initializers, so
// they are written here.
@implementation UIDeferredMenuElement (UIDeferredMenuElementFactories)

+ (instancetype)elementWithProvider:(void (^)(void (^)(NSArray<UIMenuElement *> *)))elementProvider {
    UIDeferredMenuElement *element = [[self alloc] init];
    [element _compatConfigureWithProvider:elementProvider caches:YES identifier:[self _compatDynamicIdentifier] usesFocus:NO];
    return element;
}

+ (instancetype)elementWithUncachedProvider:(void (^)(void (^)(NSArray<UIMenuElement *> *)))elementProvider {
    UIDeferredMenuElement *element = [[self alloc] init];
    [element _compatConfigureWithProvider:elementProvider caches:NO identifier:[self _compatDynamicIdentifier] usesFocus:NO];
    return element;
}

+ (instancetype)elementUsingFocusWithIdentifier:(UIDeferredMenuElementIdentifier)identifier shouldCacheItems:(BOOL)shouldCacheItems {
    UIDeferredMenuElement *element = [[self alloc] init];
    [element _compatConfigureWithProvider:nil caches:shouldCacheItems identifier:identifier usesFocus:YES];
    return element;
}

// QUIRK: a block-based element is named `com.apple.deferred-element.dynamic.`
// and a new UUID; observed on Mac Catalyst 27.0, pinned by
// `testDeferredMenuElement`.
+ (NSString *)_compatDynamicIdentifier {
    return [@"com.apple.deferred-element.dynamic." stringByAppendingString:[NSUUID UUID].UUIDString];
}

@end

@implementation UIDeferredMenuElementProvider (UIDeferredMenuElementProviderFactories)

+ (instancetype)providerWithElementProvider:(void (^)(void (^)(NSArray<UIMenuElement *> *)))elementProvider {
    return [[self alloc] initForCompatBlock:elementProvider];
}

@end
