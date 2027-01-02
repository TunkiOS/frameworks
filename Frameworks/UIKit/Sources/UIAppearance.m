#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <objc/message.h>

// Appearance proxies record the setters sent to them. Applying sends each
// recorded setter again to a matching object, from the least to the most
// specific proxy, so that the most specific value is the one left. To leave
// alone what the program set on an object itself, the setters a proxy
// records are routed through a hook that notes, per object, each property
// set outside of applying.

@interface UIKitAppearanceProxy : NSProxy {
@public
    Class _styledClass;
    NSArray<Class> *_containers;
    UITraitCollection *_trait;
    NSMutableArray<NSInvocation *> *_settings;
}
@end

static NSMutableArray<UIKitAppearanceProxy *> *UIKitAppearanceProxies(void) {
    static NSMutableArray *proxies;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ proxies = [NSMutableArray array]; });
    return proxies;
}

// Whether recorded values are being applied, so setters are not noted as the program's.
static BOOL UIKitAppearanceApplying = NO;
static const void *const UIKitAppearanceExplicitKey = &UIKitAppearanceExplicitKey;

static BOOL UIKitAppearanceIsIntegerType(const char *type) {
    while (*type && strchr("rnNoORV", *type)) type++;
    return *type && strchr("cCsSiIlLqQB", *type) != NULL;
}

// A setting's property and axes: the selector, then each integer argument from `firstAxis` on.
static NSString *UIKitAppearanceSettingKey(NSInvocation *invocation, NSString *name, NSUInteger firstAxis) {
    NSMutableString *key = [name mutableCopy];
    NSMethodSignature *signature = invocation.methodSignature;
    for (NSUInteger index = firstAxis; index < signature.numberOfArguments; index++) {
        const char *type = [signature getArgumentTypeAtIndex:index];
        if (!UIKitAppearanceIsIntegerType(type)) continue;
        long long value = 0;
        NSUInteger size = 0;
        NSGetSizeAndAlignment(type, &size, NULL);
        if (size <= sizeof(value)) [invocation getArgument:&value atIndex:index];
        [key appendFormat:@"|%lld", value];
    }
    return key;
}

static SEL UIKitAppearanceOriginal(SEL selector) {
    return NSSelectorFromString([@"_compatAppearanceOriginal_" stringByAppendingString:NSStringFromSelector(selector)]);
}

static NSMutableSet<NSString *> *UIKitAppearanceTracked(void) {
    static NSMutableSet *tracked;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ tracked = [NSMutableSet set]; });
    return tracked;
}

static BOOL UIKitAppearanceClassImplements(Class cls, SEL selector) {
    unsigned count = 0;
    Method *methods = class_copyMethodList(cls, &count);
    BOOL found = NO;
    for (unsigned index = 0; index < count && !found; index++) found = method_getName(methods[index]) == selector;
    free(methods);
    return found;
}

// QUIRK: any direct call of the setter counts, whatever the value: a view whose tint was set to nil before it
// entered a window does not take its proxy's tint. Observed with a probe app on Mac Catalyst 27.0, pinned by
// runAppearanceTintTests in Tests/AppearanceOrderTests.swift.
static void UIKitAppearanceNoteExplicit(id object, NSInvocation *invocation) {
    NSMutableSet *explicit = objc_getAssociatedObject(object, UIKitAppearanceExplicitKey);
    if (!explicit) {
        explicit = [NSMutableSet set];
        objc_setAssociatedObject(object, UIKitAppearanceExplicitKey, explicit, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    [explicit addObject:UIKitAppearanceSettingKey(invocation, NSStringFromSelector(invocation.selector), 3)];
}

// Routes `selector` through a forwarding hook at the highest class of `cls`'s ancestry that implements it, so
// one hook sees the setter whichever subclass receives it, and an override calling super is seen too. The same
// selector can belong to unrelated classes (a view's and a bar item's `setTintColor:`), so each owner is routed on
// its own; an owner already routed keeps the original it saved, and adding it a second time fails.
static void UIKitAppearanceTrack(Class cls, SEL selector) {
    NSString *name = NSStringFromSelector(selector);
    Class owner = Nil;
    for (Class level = cls; level; level = class_getSuperclass(level)) {
        if (UIKitAppearanceClassImplements(level, selector)) owner = level;
    }
    if (!owner) return;
    Method method = class_getInstanceMethod(owner, selector);
    if (!class_addMethod(owner, UIKitAppearanceOriginal(selector), method_getImplementation(method), method_getTypeEncoding(method))) return;
    [UIKitAppearanceTracked() addObject:name];

    static NSMutableSet<NSString *> *hooked;
    if (!hooked) hooked = [NSMutableSet set];
    NSString *ownerName = NSStringFromClass(owner);
    if (![hooked containsObject:ownerName]) {
        [hooked addObject:ownerName];
        SEL forward = @selector(forwardInvocation:);
        Method forwarding = class_getInstanceMethod(owner, forward);
        IMP previous = method_getImplementation(forwarding);
        IMP hook = imp_implementationWithBlock(^(id object, NSInvocation *invocation) {
            SEL kept = UIKitAppearanceOriginal(invocation.selector);
            if ([UIKitAppearanceTracked() containsObject:NSStringFromSelector(invocation.selector)] && [object respondsToSelector:kept]) {
                if (!UIKitAppearanceApplying) UIKitAppearanceNoteExplicit(object, invocation);
                invocation.selector = kept;
                [invocation invoke];
                return;
            }
            ((void (*)(id, SEL, NSInvocation *))previous)(object, forward, invocation);
        });
        class_replaceMethod(owner, forward, hook, method_getTypeEncoding(forwarding));
    }
    method_setImplementation(method, _objc_msgForward);
}

// The setters a getter reads: `fooForState:` reads `setFoo:forState:`; `isFoo` reads `setIsFoo:` or `setFoo:`.
static NSArray<NSString *> *UIKitAppearanceSetterNames(SEL getter) {
    NSString *name = NSStringFromSelector(getter);
    NSRange colon = [name rangeOfString:@":"];
    NSString *head = colon.location == NSNotFound ? name : [name substringToIndex:colon.location];
    NSString *rest = @"";
    NSRange axis = [head rangeOfString:@"For" options:NSBackwardsSearch];
    if (colon.location != NSNotFound && axis.location != NSNotFound && axis.location > 0) {
        NSString *axisName = [head substringFromIndex:axis.location];
        rest = [[[axisName substringToIndex:1] lowercaseString] stringByAppendingString:[axisName substringFromIndex:1]];
        rest = [rest stringByAppendingString:[name substringFromIndex:colon.location]];
        head = [head substringToIndex:axis.location];
    }
    NSMutableArray *names = [NSMutableArray array];
    void (^add)(NSString *) = ^(NSString *property) {
        if (property.length == 0) return;
        NSString *capital = [[[property substringToIndex:1] uppercaseString] stringByAppendingString:[property substringFromIndex:1]];
        [names addObject:[NSString stringWithFormat:@"set%@:%@", capital, rest]];
    };
    add(head);
    if (head.length > 2 && [head hasPrefix:@"is"] && isupper([head characterAtIndex:2])) add([head substringFromIndex:2]);
    return names;
}

@implementation UIKitAppearanceProxy

- (NSMethodSignature *)methodSignatureForSelector:(SEL)selector {
    return [_styledClass instanceMethodSignatureForSelector:selector];
}

- (BOOL)respondsToSelector:(SEL)selector {
    return class_respondsToSelector(object_getClass(self), selector);
}

- (void)forwardInvocation:(NSInvocation *)invocation {
    NSMethodSignature *signature = invocation.methodSignature;
    NSString *name = NSStringFromSelector(invocation.selector);
    if ([name hasPrefix:@"set"] && signature.numberOfArguments >= 3 && signature.methodReturnLength == 0) {
        [invocation retainArguments];
        NSString *key = UIKitAppearanceSettingKey(invocation, name, 3);
        for (NSUInteger index = 0; index < _settings.count; index++) {
            NSInvocation *kept = _settings[index];
            if ([UIKitAppearanceSettingKey(kept, NSStringFromSelector(kept.selector), 3) isEqualToString:key]) {
                [_settings removeObjectAtIndex:index];
                break;
            }
        }
        [_settings addObject:invocation];
        UIKitAppearanceTrack(_styledClass, invocation.selector);
        return;
    }
    // A getter answers the value its setter recorded, or zero.
    NSUInteger length = signature.methodReturnLength;
    void *value = calloc(1, length > 0 ? length : 1);
    for (NSString *setterName in UIKitAppearanceSetterNames(invocation.selector)) {
        NSString *wanted = UIKitAppearanceSettingKey(invocation, setterName, 2);
        for (NSInvocation *kept in _settings) {
            NSUInteger size = 0;
            NSGetSizeAndAlignment([kept.methodSignature getArgumentTypeAtIndex:2], &size, NULL);
            if (size == length && [UIKitAppearanceSettingKey(kept, NSStringFromSelector(kept.selector), 3) isEqualToString:wanted]) {
                [kept getArgument:value atIndex:2];
            }
        }
    }
    if (length > 0) [invocation setReturnValue:value];
    free(value);
}

@end

static id UIKitAppearanceProxyFor(Class cls, NSArray<Class> *containers, UITraitCollection *trait) {
    for (UIKitAppearanceProxy *proxy in UIKitAppearanceProxies()) {
        if (proxy->_styledClass != cls || ![proxy->_containers isEqualToArray:containers]) continue;
        if ((proxy->_trait == nil) != (trait == nil) || (trait && ![proxy->_trait isEqual:trait])) continue;
        return proxy;
    }
    UIKitAppearanceProxy *proxy = [UIKitAppearanceProxy alloc];
    proxy->_styledClass = cls;
    proxy->_containers = [containers copy];
    proxy->_trait = trait;
    proxy->_settings = [NSMutableArray array];
    [UIKitAppearanceProxies() addObject:proxy];
    return proxy;
}

static NSArray<Class> *UIKitAppearanceContainerList(Class first, va_list rest) {
    NSMutableArray *containers = [NSMutableArray array];
    for (Class container = first; container; container = va_arg(rest, Class)) [containers addObject:container];
    return containers;
}

#define UIKitAppearanceClassMethods \
+ (instancetype)appearance { \
    return UIKitAppearanceProxyFor(self, @[], nil); \
} \
+ (instancetype)appearanceWhenContainedIn:(Class<UIAppearanceContainer>)ContainerClass, ... { \
    va_list rest; \
    va_start(rest, ContainerClass); \
    NSArray *containers = UIKitAppearanceContainerList(ContainerClass, rest); \
    va_end(rest); \
    return UIKitAppearanceProxyFor(self, containers, nil); \
} \
+ (instancetype)appearanceWhenContainedInInstancesOfClasses:(NSArray<Class<UIAppearanceContainer>> *)containerTypes { \
    return UIKitAppearanceProxyFor(self, containerTypes ?: @[], nil); \
} \
+ (instancetype)appearanceForTraitCollection:(UITraitCollection *)trait { \
    return UIKitAppearanceProxyFor(self, @[], trait); \
} \
+ (instancetype)appearanceForTraitCollection:(UITraitCollection *)trait whenContainedIn:(Class<UIAppearanceContainer>)ContainerClass, ... { \
    va_list rest; \
    va_start(rest, ContainerClass); \
    NSArray *containers = UIKitAppearanceContainerList(ContainerClass, rest); \
    va_end(rest); \
    return UIKitAppearanceProxyFor(self, containers, trait); \
} \
+ (instancetype)appearanceForTraitCollection:(UITraitCollection *)trait whenContainedInInstancesOfClasses:(NSArray<Class<UIAppearanceContainer>> *)containerTypes { \
    return UIKitAppearanceProxyFor(self, containerTypes ?: @[], trait); \
}

@implementation UIView (UIAppearanceAdoption)
UIKitAppearanceClassMethods
@end

@implementation UIBarItem (UIAppearanceAdoption)
UIKitAppearanceClassMethods
@end

@implementation UIViewController (UIAppearanceAdoption)
@end

@implementation UIPresentationController (UIAppearanceAdoption)
@end

// The containers around an object, innermost first: each superview, and the controller whose view it is. A bar
// item is inside the bar that shows it.
static NSArray *UIKitAppearanceAncestors(id object, UIView *within) {
    NSMutableArray *ancestors = [NSMutableArray array];
    UIView *first = within ?: ([object isKindOfClass:[UIView class]] ? ((UIView *)object).superview : nil);
    for (UIView *view = first; view; view = view.superview) {
        [ancestors addObject:view];
        UIResponder *next = view.nextResponder;
        if ([next isKindOfClass:[UIViewController class]]) [ancestors addObject:next];
    }
    return ancestors;
}

// How far out, among the ancestors, the containers are found in order, innermost first; NSNotFound if not.
static NSUInteger UIKitAppearanceOutermostMatch(NSArray<Class> *containers, NSArray *ancestors) {
    NSUInteger next = 0, position = 0;
    for (NSUInteger index = 0; index < ancestors.count && next < containers.count; index++) {
        if ([ancestors[index] isKindOfClass:containers[next]]) {
            next++;
            position = index;
        }
    }
    return next == containers.count ? position : NSNotFound;
}

static NSInteger UIKitAppearanceClassDepth(Class cls) {
    NSInteger depth = 0;
    for (Class level = cls; level; level = class_getSuperclass(level)) depth++;
    return depth;
}

// The bar items a bar shows.
static NSArray<UIBarItem *> *UIKitAppearanceBarItems(UIView *bar) {
    NSMutableArray *items = [NSMutableArray array];
    if ([bar isKindOfClass:[UIToolbar class]]) [items addObjectsFromArray:((UIToolbar *)bar).items ?: @[]];
    if ([bar isKindOfClass:[UITabBar class]]) [items addObjectsFromArray:((UITabBar *)bar).items ?: @[]];
    if ([bar isKindOfClass:[UINavigationBar class]]) {
        for (UINavigationItem *item in ((UINavigationBar *)bar).items) {
            [items addObjectsFromArray:item.leftBarButtonItems ?: @[]];
            [items addObjectsFromArray:item.rightBarButtonItems ?: @[]];
            if (item.backBarButtonItem) [items addObject:item.backBarButtonItem];
        }
    }
    return items;
}

static void UIKitAppearanceApply(id object, UIView *within, UITraitCollection *traits);

// The values of its proxies that a bar item keeps (BarItemProxyLooks.swift).
@interface UIBarItem (UIKitProxyLooks)
- (UIBarItem *)_compatProxyLook;
- (void)_compatProxyLookChanged;
@end

// The items a bar had when it was styled last.
static const char UIKitAppearanceStyledItemsKey;

// Styles a bar's items: all of them, or only those it was given since the last time.
static void UIKitAppearanceStyleItems(UIView *bar, UITraitCollection *traits, BOOL all) {
    NSArray<UIBarItem *> *items = UIKitAppearanceBarItems(bar);
    NSHashTable *styled = objc_getAssociatedObject(bar, &UIKitAppearanceStyledItemsKey);
    NSHashTable *now = [NSHashTable hashTableWithOptions:NSPointerFunctionsWeakMemory | NSPointerFunctionsObjectPointerPersonality];
    for (UIBarItem *item in items) [now addObject:item];
    objc_setAssociatedObject(bar, &UIKitAppearanceStyledItemsKey, now, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    for (UIBarItem *item in items) {
        if (all || ![styled containsObject:item]) UIKitAppearanceApply(item, bar, traits);
    }
}

@implementation NSObject (UIAppearanceApplication)

- (void)_compatApplyAppearance {
    if (UIKitAppearanceProxies().count == 0) return;
    UITraitCollection *traits = [self respondsToSelector:@selector(traitCollection)] ? [(id)self traitCollection] : nil;
    UIKitAppearanceApply(self, nil, traits);
    // A bar's items are styled with the bar, apart from their own properties: see BarItemProxyLooks.swift.
    if ([self isKindOfClass:[UIView class]]) UIKitAppearanceStyleItems((UIView *)self, traits, YES);
}

@end

@implementation UIView (UIAppearanceApplication)

- (void)_compatStyleBarItems {
    if (self.window && UIKitAppearanceProxies().count > 0) UIKitAppearanceStyleItems(self, self.traitCollection, NO);
}

@end

static void UIKitAppearanceApply(id object, UIView *within, UITraitCollection *traits) {
    NSArray *proxies = UIKitAppearanceProxies();
    NSArray *ancestors = UIKitAppearanceAncestors(object, within);
    NSMutableArray<NSArray *> *matches = [NSMutableArray array];
    for (UIKitAppearanceProxy *proxy in proxies) {
        if (proxy->_settings.count == 0 || ![object isKindOfClass:proxy->_styledClass]) continue;
        if (proxy->_trait && !(traits && [traits containsTraitsInCollection:proxy->_trait])) continue;
        NSInteger outer = 0;
        if (proxy->_containers.count > 0) {
            NSUInteger position = UIKitAppearanceOutermostMatch(proxy->_containers, ancestors);
            if (position == NSNotFound) continue;
            outer = (NSInteger)position + 1;
        }
        // Sorted into the order they are applied, the most specific last: any containment beats none, a match
        // farther out beats a nearer one, then a longer chain, a nearer class and a trait condition break ties.
        // QUIRK: the documentation gives only "the outermost container wins". That a superclass's contained
        // proxy beats a subclass's plain one, and that a chain beats a single container found equally far out,
        // was observed with a probe app on Mac Catalyst 27.0, pinned by runAppearanceContainmentOrderTests in
        // Tests/AppearanceOrderTests.swift.
        // QUIRK: a proxy with a matching trait collection beats the same class's plain proxy whichever was set
        // first, and loses to a subclass's plain proxy and to a contained one. Observed with a probe app on Mac
        // Catalyst 27.0, pinned by runAppearanceTraitOrderTests in Tests/AppearanceOrderTests.swift.
        [matches addObject:@[ @(proxy->_containers.count > 0), @(outer), @(proxy->_containers.count),
                              @(UIKitAppearanceClassDepth(proxy->_styledClass)), @(proxy->_trait != nil), proxy ]];
    }
    if (matches.count == 0) return;
    [matches sortWithOptions:NSSortStable usingComparator:^NSComparisonResult(NSArray *a, NSArray *b) {
        for (NSUInteger index = 0; index < 5; index++) {
            NSComparisonResult order = [a[index] compare:b[index]];
            if (order != NSOrderedSame) return order;
        }
        return NSOrderedSame;
    }];
    NSSet *explicit = objc_getAssociatedObject(object, UIKitAppearanceExplicitKey);
    UIBarItem *look = [object isKindOfClass:[UIBarItem class]] ? [object _compatProxyLook] : nil;
    BOOL wasApplying = UIKitAppearanceApplying;
    UIKitAppearanceApplying = YES;
    for (NSArray *match in matches) {
        UIKitAppearanceProxy *proxy = match.lastObject;
        for (NSInvocation *setting in proxy->_settings) {
            NSString *key = UIKitAppearanceSettingKey(setting, NSStringFromSelector(setting.selector), 3);
            if (![object respondsToSelector:setting.selector]) continue;
            // The attributes of a bar item's title and badge are drawn key by key, its own first.
            BOOL merges = look && strstr(sel_getName(setting.selector), "TextAttributes:forState:");
            if (!merges && [explicit containsObject:key]) continue;
            NSMethodSignature *signature = setting.methodSignature;
            NSInvocation *copy = [NSInvocation invocationWithMethodSignature:signature];
            copy.selector = setting.selector;
            for (NSUInteger index = 2; index < signature.numberOfArguments; index++) {
                NSUInteger size = 0;
                NSGetSizeAndAlignment([signature getArgumentTypeAtIndex:index], &size, NULL);
                void *buffer = calloc(1, size);
                [setting getArgument:buffer atIndex:index];
                [copy setArgument:buffer atIndex:index];
                free(buffer);
            }
            [copy invokeWithTarget:[look respondsToSelector:setting.selector] ? look : object];
        }
    }
    UIKitAppearanceApplying = wasApplying;
    if (look) [object _compatProxyLookChanged];
}
