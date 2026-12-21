#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <objc/runtime.h>

// The accessibility state objects keep. There is an assistive technology to
// answer only when the platform installs one, so every object keeps what it
// is told and reads it back. The words for roles and actions and the sink
// that notifications go to are in AppKitPrivate, reached through the Swift
// class in NSAccessibilityFunctions.swift, found by its runtime name.

NS_ASSUME_NONNULL_BEGIN

@interface NSObject (AppKitAccessibilitySupport)
+ (NSString *)roleDescription:(NSString *)role subrole:(nullable NSString *)subrole;
+ (NSString *)actionDescription:(NSString *)action;
+ (void)post:(NSString *)notification element:(id)element userInfo:(nullable NSDictionary<NSString *, id> *)userInfo;
+ (BOOL)setMayContainProtectedContent:(BOOL)flag;
@end

/// The Swift class that reaches AppKitPrivate.
static Class Support(void) {
    static Class support;
    if (support == Nil) support = NSClassFromString(@"_AppKitAccessibilitySupport");
    return support;
}

#pragma mark - Functions

NSString *_Nullable NSAccessibilityRoleDescription(NSAccessibilityRole role, NSAccessibilitySubrole _Nullable subrole) {
    return [Support() roleDescription:role subrole:subrole];
}

NSString *_Nullable NSAccessibilityRoleDescriptionForUIElement(id element) {
    if (![element respondsToSelector:@selector(accessibilityRole)]) return nil;
    NSAccessibilityRole role = [element accessibilityRole];
    if (!role) return nil;
    NSAccessibilitySubrole subrole = [element respondsToSelector:@selector(accessibilitySubrole)] ? [element accessibilitySubrole] : nil;
    return [Support() roleDescription:role subrole:subrole];
}

NSString *_Nullable NSAccessibilityActionDescription(NSAccessibilityActionName action) {
    return [Support() actionDescription:action];
}

// Ignored elements are not looked through here: each function answers with
// what it is given.
_Nullable id NSAccessibilityUnignoredAncestor(id element) { return element; }
_Nullable id NSAccessibilityUnignoredDescendant(id element) { return element; }
NSArray *NSAccessibilityUnignoredChildren(NSArray *originalChildren) { return originalChildren; }
NSArray *NSAccessibilityUnignoredChildrenForOnlyChild(id originalChild) { return @[ originalChild ]; }

void NSAccessibilityPostNotification(id element, NSAccessibilityNotificationName notification) {
    [Support() post:notification element:element userInfo:nil];
}

void NSAccessibilityPostNotificationWithUserInfo(id element, NSAccessibilityNotificationName notification,
                                                 NSDictionary<NSAccessibilityNotificationUserInfoKey, id> *_Nullable userInfo) {
    [Support() post:notification element:element userInfo:userInfo];
}

/// The rectangle on screen; unchanged for a view in no window.
NSRect NSAccessibilityFrameInView(NSView *parentView, NSRect frame) {
    NSWindow *window = parentView.window;
    if (!window) return frame;
    return [window convertRectToScreen:[parentView convertRect:frame toView:nil]];
}

NSPoint NSAccessibilityPointInView(NSView *parentView, NSPoint point) {
    return NSAccessibilityFrameInView(parentView, NSMakeRect(point.x, point.y, 0, 0)).origin;
}

BOOL NSAccessibilitySetMayContainProtectedContent(BOOL flag) {
    return [Support() setMayContainProtectedContent:flag];
}

/// A reference that does not keep its object alive.
@interface _AppKitAccessibilityWeakBox : NSObject
@property (nonatomic, weak, nullable) id object;
@end

@implementation _AppKitAccessibilityWeakBox
@end

static const void *const AccessibilityStateKey = &AccessibilityStateKey;
static const void *const AccessibilityOverridesKey = &AccessibilityOverridesKey;

/// The object's stored state, made the first time something is stored.
static NSMutableDictionary<NSString *, id> *State(id object, BOOL make) {
    NSMutableDictionary *state = objc_getAssociatedObject(object, AccessibilityStateKey);
    if (!state && make) {
        state = [NSMutableDictionary dictionary];
        objc_setAssociatedObject(object, AccessibilityStateKey, state, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return state;
}

static id _Nullable Stored(id object, NSString *key) {
    id value = State(object, NO)[key];
    return [value isKindOfClass:[_AppKitAccessibilityWeakBox class]] ? [(_AppKitAccessibilityWeakBox *)value object] : value;
}

static void Store(id object, NSString *key, id _Nullable value) {
    if (value) State(object, YES)[key] = value;
    else [State(object, NO) removeObjectForKey:key];
}

static void StoreWeakly(id object, NSString *key, id _Nullable value) {
    if (!value) { Store(object, key, nil); return; }
    _AppKitAccessibilityWeakBox *box = [_AppKitAccessibilityWeakBox new];
    box.object = value;
    Store(object, key, box);
}

static BOOL Flag(id object, NSString *key, BOOL fallback) {
    NSNumber *value = Stored(object, key);
    return value ? value.boolValue : fallback;
}

static void SetFlag(id object, NSString *key, BOOL value) { Store(object, key, @(value)); }

static NSRect FrameValue(id object, NSString *key, BOOL *found) {
    NSValue *value = Stored(object, key);
    if (found) *found = value != nil;
    return value ? value.rectValue : NSZeroRect;
}

#pragma mark - The state every responder, cell, menu, item and element keeps

/// Holds the accessors that are given to each class that keeps the state.
@interface _AppKitAccessibilityState : NSObject
@end

@implementation _AppKitAccessibilityState

/// Gives each class the accessors it does not define itself.
+ (void)load {
    unsigned int count = 0;
    Method *methods = class_copyMethodList(self, &count);
    for (Class target in @[ [NSResponder class], [NSCell class], [NSMenu class], [NSMenuItem class], [NSAccessibilityElement class] ]) {
        for (unsigned int index = 0; index < count; index++) {
            class_addMethod(target, method_getName(methods[index]), method_getImplementation(methods[index]),
                            method_getTypeEncoding(methods[index]));
        }
    }
    free(methods);
}

- (BOOL)isAccessibilityElement { return Flag(self, @"element", NO); }
- (void)setAccessibilityElement:(BOOL)flag { SetFlag(self, @"element", flag); }

/// The frame set; for a view without one, its bounds on screen.
- (NSRect)accessibilityFrame {
    BOOL found = NO;
    NSRect frame = FrameValue(self, @"frame", &found);
    if (!found && [(id)self isKindOfClass:[NSView class]]) {
        NSView *view = (NSView *)(id)self;
        if (view.window) return NSAccessibilityFrameInView(view, view.bounds);
    }
    return frame;
}
- (void)setAccessibilityFrame:(NSRect)frame { Store(self, @"frame", [NSValue valueWithRect:frame]); }

- (BOOL)isAccessibilityFocused { return Flag(self, @"focused", NO); }
- (void)setAccessibilityFocused:(BOOL)flag { SetFlag(self, @"focused", flag); }

- (nullable id)accessibilityValue { return Stored(self, @"value"); }
- (void)setAccessibilityValue:(nullable id)value { Store(self, @"value", value); }

- (nullable NSString *)accessibilityValueDescription { return Stored(self, @"valueDescription"); }
- (void)setAccessibilityValueDescription:(nullable NSString *)text { Store(self, @"valueDescription", [text copy]); }

- (nullable NSAccessibilitySubrole)accessibilitySubrole { return Stored(self, @"subrole"); }
- (void)setAccessibilitySubrole:(nullable NSAccessibilitySubrole)subrole { Store(self, @"subrole", [subrole copy]); }

- (nullable NSString *)accessibilityTitle { return Stored(self, @"title"); }
- (void)setAccessibilityTitle:(nullable NSString *)title { Store(self, @"title", [title copy]); }

- (nullable id)accessibilityTitleUIElement { return Stored(self, @"titleUIElement"); }
- (void)setAccessibilityTitleUIElement:(nullable id)element { StoreWeakly(self, @"titleUIElement", element); }

- (nullable id)accessibilityParent { return Stored(self, @"parent"); }
- (void)setAccessibilityParent:(nullable id)parent { StoreWeakly(self, @"parent", parent); }

- (nullable NSAccessibilityRole)accessibilityRole { return Stored(self, @"role"); }
- (void)setAccessibilityRole:(nullable NSAccessibilityRole)role { Store(self, @"role", [role copy]); }

- (nullable NSString *)accessibilityRoleDescription { return Stored(self, @"roleDescription"); }
- (void)setAccessibilityRoleDescription:(nullable NSString *)text { Store(self, @"roleDescription", [text copy]); }

- (BOOL)isAccessibilitySelected { return Flag(self, @"selected", NO); }
- (void)setAccessibilitySelected:(BOOL)flag { SetFlag(self, @"selected", flag); }

- (nullable NSString *)accessibilityIdentifier { return Stored(self, @"identifier"); }
- (void)setAccessibilityIdentifier:(nullable NSString *)identifier { Store(self, @"identifier", [identifier copy]); }

- (nullable NSString *)accessibilityHelp { return Stored(self, @"help"); }
- (void)setAccessibilityHelp:(nullable NSString *)help { Store(self, @"help", [help copy]); }

- (BOOL)isAccessibilityEnabled { return Flag(self, @"enabled", YES); }
- (void)setAccessibilityEnabled:(BOOL)flag { SetFlag(self, @"enabled", flag); }

- (nullable NSArray *)accessibilityChildren { return Stored(self, @"children"); }
- (void)setAccessibilityChildren:(nullable NSArray *)children { Store(self, @"children", [children copy]); }

- (nullable NSString *)accessibilityLabel { return Stored(self, @"label"); }
- (void)setAccessibilityLabel:(nullable NSString *)label { Store(self, @"label", [label copy]); }

@end

#pragma mark - The attribute interface of every object

/// The attributes answered from the properties, by attribute name.
static NSDictionary<NSString *, NSString *> *AttributeGetters(void) {
    static NSDictionary *getters;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        getters = @{
            NSAccessibilityRoleAttribute: @"accessibilityRole",
            NSAccessibilitySubroleAttribute: @"accessibilitySubrole",
            NSAccessibilityRoleDescriptionAttribute: @"accessibilityRoleDescription",
            NSAccessibilityDescriptionAttribute: @"accessibilityLabel",
            NSAccessibilityTitleAttribute: @"accessibilityTitle",
            NSAccessibilityHelpAttribute: @"accessibilityHelp",
            NSAccessibilityValueAttribute: @"accessibilityValue",
            NSAccessibilityValueDescriptionAttribute: @"accessibilityValueDescription",
            NSAccessibilityIdentifierAttribute: @"accessibilityIdentifier",
            NSAccessibilityChildrenAttribute: @"accessibilityChildren",
            NSAccessibilityParentAttribute: @"accessibilityParent",
            NSAccessibilityTitleUIElementAttribute: @"accessibilityTitleUIElement",
            NSAccessibilityEnabledAttribute: @"isAccessibilityEnabled",
            NSAccessibilityFocusedAttribute: @"isAccessibilityFocused",
            NSAccessibilitySelectedAttribute: @"isAccessibilitySelected",
        };
    });
    return getters;
}

@implementation NSObject (NSAccessibility)

/// The attributes the properties answer, then any overridden.
- (NSArray<NSAccessibilityAttributeName> *)accessibilityAttributeNames {
    NSMutableArray *names = [NSMutableArray array];
    [AttributeGetters() enumerateKeysAndObjectsUsingBlock:^(NSString *attribute, NSString *getter, BOOL *stop) {
        if ([self respondsToSelector:NSSelectorFromString(getter)]) [names addObject:attribute];
    }];
    [names sortUsingSelector:@selector(compare:)];
    for (NSString *attribute in [objc_getAssociatedObject(self, AccessibilityOverridesKey) allKeys]) {
        if (![names containsObject:attribute]) [names addObject:attribute];
    }
    return names;
}

/// The value overridden for the attribute, or else the matching
/// property's, through key-value coding so that flags come back as numbers.
- (nullable id)accessibilityAttributeValue:(NSAccessibilityAttributeName)attribute {
    id overridden = [objc_getAssociatedObject(self, AccessibilityOverridesKey) objectForKey:attribute];
    if (overridden) return overridden;
    NSString *getter = AttributeGetters()[attribute];
    if (!getter || ![self respondsToSelector:NSSelectorFromString(getter)]) return nil;
    return [self valueForKey:getter];
}

- (NSArray<NSAccessibilityActionName> *)accessibilityActionNames { return @[]; }

- (void)accessibilityPerformAction:(NSAccessibilityActionName)action {}

- (BOOL)accessibilityIsIgnored { return YES; }

- (nullable id)accessibilityHitTest:(NSPoint)point { return self; }

- (nullable id)accessibilityFocusedUIElement { return self; }

@end

@implementation NSObject (NSAccessibilityAdditions)

- (BOOL)accessibilitySetOverrideValue:(nullable id)value forAttribute:(NSAccessibilityAttributeName)attribute {
    NSMutableDictionary *overrides = objc_getAssociatedObject(self, AccessibilityOverridesKey);
    if (!overrides) {
        overrides = [NSMutableDictionary dictionary];
        objc_setAssociatedObject(self, AccessibilityOverridesKey, overrides, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    if (value) overrides[attribute] = value;
    else [overrides removeObjectForKey:attribute];
    return YES;
}

@end

#pragma mark - Elements

@implementation NSAccessibilityElement

+ (id)accessibilityElementWithRole:(NSAccessibilityRole)role frame:(NSRect)frame label:(nullable NSString *)label parent:(nullable id)parent {
    NSAccessibilityElement *element = [[self alloc] init];
    element.accessibilityRole = role;
    element.accessibilityFrame = frame;
    element.accessibilityLabel = label;
    element.accessibilityParent = parent;
    return element;
}

- (void)accessibilityAddChildElement:(NSAccessibilityElement *)childElement {
    NSArray *children = self.accessibilityChildren ?: @[];
    self.accessibilityChildren = [children arrayByAddingObject:childElement];
    childElement.accessibilityParent = self;
}

/// The frame set last: the frame itself, or the frame in the parent's space
/// placed on the parent (through the view's coordinates for a view).
- (NSRect)accessibilityFrame {
    BOOL inParent = Flag(self, @"framedInParent", NO);
    id parent = self.accessibilityParent;
    if (!inParent || !parent) return FrameValue(self, @"frame", NULL);
    NSRect local = self.accessibilityFrameInParentSpace;
    if ([parent isKindOfClass:[NSView class]]) return NSAccessibilityFrameInView(parent, local);
    NSPoint origin = [parent respondsToSelector:@selector(accessibilityFrame)] ? [parent accessibilityFrame].origin : NSZeroPoint;
    return NSMakeRect(origin.x + local.origin.x, origin.y + local.origin.y, local.size.width, local.size.height);
}

- (void)setAccessibilityFrame:(NSRect)frame {
    Store(self, @"frame", [NSValue valueWithRect:frame]);
    SetFlag(self, @"framedInParent", NO);
}

- (NSRect)accessibilityFrameInParentSpace { return FrameValue(self, @"frameInParentSpace", NULL); }

- (void)setAccessibilityFrameInParentSpace:(NSRect)frame {
    Store(self, @"frameInParentSpace", [NSValue valueWithRect:frame]);
    SetFlag(self, @"framedInParent", YES);
}

/// An element is one unless told otherwise.
- (BOOL)isAccessibilityElement { return Flag(self, @"element", YES); }

/// An element is not enabled until told so.
- (BOOL)isAccessibilityEnabled { return Flag(self, @"enabled", NO); }

@end

NS_ASSUME_NONNULL_END

#endif
