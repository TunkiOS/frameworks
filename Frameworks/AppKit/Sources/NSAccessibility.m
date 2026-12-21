#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <objc/message.h>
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

@interface NSObject (AppKitAccessibilityDefaults)
+ (NSDictionary<NSString *, id> *)defaultsForClassChain:(NSArray<NSString *> *)chain;
+ (NSString *)buttonRole:(NSInteger)kind;
+ (nullable NSString *)buttonSubrole:(NSInteger)kind;
+ (BOOL)buttonHasState:(NSInteger)kind;
+ (NSString *)windowSubroleWithTitled:(BOOL)titled utility:(BOOL)utility;
+ (NSArray<NSString *> *)actionsForRole:(nullable NSString *)role;
+ (double)sliderStepWithMinimum:(double)minimum maximum:(double)maximum;
+ (NSInteger)lineForIndex:(NSInteger)index in:(NSString *)text;
+ (NSRange)rangeForLine:(NSInteger)line in:(NSString *)text;
+ (NSRange)composedRangeAt:(NSInteger)index in:(NSString *)text;
+ (nullable NSString *)substring:(NSString *)text range:(NSRange)range;
+ (NSString *)colorNameWithRed:(double)red green:(double)green blue:(double)blue alpha:(double)alpha;
+ (BOOL)valueIsSettableForRole:(nullable NSString *)role;
+ (BOOL)focusIsSettableForRole:(nullable NSString *)role;
+ (NSString *)badArgumentReasonWithAttribute:(NSString *)attribute valueClass:(NSString *)valueClass value:(NSString *)value element:(NSString *)element;
+ (NSString *)badArgumentErrorCode;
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

/// Raises NSAccessibilityException, saying which attribute was given which
/// value, with the bad-argument error code.
void NSAccessibilityRaiseBadArgumentException(id element, NSAccessibilityAttributeName attribute, id value) {
    NSString *reason = [Support() badArgumentReasonWithAttribute:attribute ? attribute : @"(null)"
                                                     valueClass:value ? NSStringFromClass([value class]) : @"(null)"
                                                          value:value ? [value description] : @"(null)"
                                                        element:element ? [element description] : @"(null)"];
    @throw [NSException exceptionWithName:NSAccessibilityException reason:reason
                                 userInfo:@{ NSAccessibilityErrorCodeExceptionInfo: [Support() badArgumentErrorCode] }];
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

#pragma mark - What objects answer before they are told

/// The class's defaults, from the nearest class in its chain that has
/// its own, kept for each class.
static NSDictionary<NSString *, id> *ClassDefaults(id object) {
    static NSMutableDictionary<NSString *, NSDictionary *> *cache;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ cache = [NSMutableDictionary dictionary]; });
    NSString *name = NSStringFromClass([object class]);
    @synchronized (cache) {
        NSDictionary *found = cache[name];
        if (found) return found;
        NSMutableArray *chain = [NSMutableArray array];
        for (Class cls = [object class]; cls; cls = class_getSuperclass(cls)) [chain addObject:NSStringFromClass(cls)];
        found = [Support() defaultsForClassChain:chain];
        cache[name] = found;
        return found;
    }
}

/// The view a cell is drawn in, when it is a cell that has one.
static NSView *_Nullable ControlView(id object) {
    return [object isKindOfClass:[NSCell class]] ? [(NSCell *)object controlView] : nil;
}

/// The window an object is in: its own for a window, a view's, or a
/// cell's view's.
static NSWindow *_Nullable WindowOf(id object) {
    if ([object isKindOfClass:[NSWindow class]]) return object;
    if ([object isKindOfClass:[NSView class]]) return [(NSView *)object window];
    return ControlView(object).window;
}

/// The text a text field cell shows, or nil for any other object.
static NSString *_Nullable CellText(id object) {
    return [object isKindOfClass:[NSTextFieldCell class]] ? [(NSTextFieldCell *)object stringValue] : nil;
}

/// Whether the object is a text field cell that can be typed in, the only
/// kind that answers for lines.
static BOOL IsEditableText(id object) {
    return [object isKindOfClass:[NSTextFieldCell class]] && [(NSTextFieldCell *)object isEditable];
}

static NSString *_Nullable DefaultRole(id object) {
    if ([object isKindOfClass:[NSButtonCell class]] && ![object isKindOfClass:[NSMenuItemCell class]]) {
        return [Support() buttonRole:[(NSButtonCell *)object _compatButtonType]];
    }
    // QUIRK: on macOS 27.0.1 the system's text field cell was static text
    // until it could be typed in, and a text field then; pinned by
    // AccessibilityStateTests.
    if ([object isMemberOfClass:[NSTextFieldCell class]] && IsEditableText(object)) return NSAccessibilityTextFieldRole;
    return ClassDefaults(object)[@"role"];
}

static NSString *_Nullable DefaultSubrole(id object) {
    if ([object isKindOfClass:[NSButtonCell class]] && ![object isKindOfClass:[NSMenuItemCell class]]) {
        return [Support() buttonSubrole:[(NSButtonCell *)object _compatButtonType]];
    }
    if ([object isKindOfClass:[NSWindow class]]) {
        NSWindowStyleMask mask = [(NSWindow *)object styleMask];
        return [Support() windowSubroleWithTitled:(mask & NSWindowStyleMaskTitled) != 0
                                          utility:(mask & NSWindowStyleMaskUtilityWindow) != 0];
    }
    return ClassDefaults(object)[@"subrole"];
}

/// The elements under a view: each subview that is an element, and the
/// elements under each that is not; a control's cell stands for it.
static NSArray *ViewChildren(NSView *view) {
    if ([view isKindOfClass:[NSControl class]]) {
        NSCell *cell = [(NSControl *)view cell];
        return cell ? @[ cell ] : @[];
    }
    NSMutableArray *children = [NSMutableArray array];
    for (NSView *subview in view.subviews) {
        if (subview.isHidden) continue;
        if ([subview isAccessibilityElement]) [children addObject:subview];
        else [children addObjectsFromArray:[subview accessibilityChildren] ?: @[]];
    }
    return children;
}

/// The nearest element above a view, or its window; none for a view that
/// is in no window.
static id _Nullable ViewParent(NSView *view) {
    if (!view.window) return nil;
    for (NSView *above = view.superview; above; above = above.superview) {
        if ([above isAccessibilityElement]) return above;
    }
    return view.window;
}

static NSString *_Nullable DefaultTitle(id object) {
    if ([object isKindOfClass:[NSButton class]]) return [(NSButton *)object title];
    if ([object isKindOfClass:[NSButtonCell class]] && ![object isKindOfClass:[NSMenuItemCell class]]) return [(NSButtonCell *)object title];
    if ([object isKindOfClass:[NSWindow class]]) return [(NSWindow *)object title];
    if ([object isKindOfClass:[NSMenuItem class]]) return [(NSMenuItem *)object title];
    if ([object isKindOfClass:[NSApplication class]]) return [NSProcessInfo processInfo].processName;
    return nil;
}

static id _Nullable DefaultValue(id object) {
    if ([object isKindOfClass:[NSSliderCell class]] || [object isKindOfClass:[NSStepperCell class]]) {
        return @([(NSCell *)object doubleValue]);
    }
    if ([object isKindOfClass:[NSTextFieldCell class]]) return [(NSTextFieldCell *)object stringValue];
    if ([object isKindOfClass:[NSButtonCell class]] && ![object isKindOfClass:[NSMenuItemCell class]]) {
        NSButtonCell *cell = object;
        return [Support() buttonHasState:cell._compatButtonType] ? @(cell.state) : nil;
    }
    return nil;
}

/// What an object answers for a property it was not told, by the
/// property's name; nil for the empty answer.
/// QUIRK: on macOS 27.0.1 the system's objects answered these from what
/// they are (titles, values, parents, children and the states of windows),
/// as read back from new objects; pinned by AccessibilityStateTests.
static id _Nullable Derived(id object, NSString *key) {
    static NSDictionary<NSString *, id _Nullable (^)(id)> *answers;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        answers = @{
            @"accessibilityRole": ^id (id o) { return DefaultRole(o); },
            @"accessibilitySubrole": ^id (id o) { return DefaultSubrole(o); },
            @"accessibilityRoleDescription": ^id (id o) {
                NSString *role = [o accessibilityRole];
                return role ? NSAccessibilityRoleDescription(role, [o accessibilitySubrole]) : nil;
            },
            @"accessibilityElement": ^id (id o) { return ClassDefaults(o)[@"element"]; },
            @"accessibilityEnabled": ^id (id o) {
                if ([o isKindOfClass:[NSControl class]]) return @([(NSControl *)o isEnabled]);
                if ([o isKindOfClass:[NSCell class]]) return @([(NSCell *)o isEnabled]);
                if ([o isKindOfClass:[NSMenuItem class]]) {
                    // QUIRK: on macOS 27.0.1 an item with neither an action
                    // nor a submenu read as not enabled; pinned by
                    // AccessibilityStateTests.
                    NSMenuItem *item = o;
                    return @(item.isEnabled && (item.action != NULL || item.hasSubmenu));
                }
                return ClassDefaults(o)[@"enabled"];
            },
            @"accessibilityTitle": ^id (id o) { return DefaultTitle(o); },
            @"accessibilityLabel": ^id (id o) { return DefaultTitle(o); },
            @"accessibilityValue": ^id (id o) { return DefaultValue(o); },
            @"accessibilityMinValue": ^id (id o) {
                return [o respondsToSelector:@selector(minValue)] && [o isKindOfClass:[NSCell class]] ? @([(NSSliderCell *)o minValue]) : nil;
            },
            @"accessibilityMaxValue": ^id (id o) {
                return [o respondsToSelector:@selector(maxValue)] && [o isKindOfClass:[NSCell class]] ? @([(NSSliderCell *)o maxValue]) : nil;
            },
            @"accessibilityOrientation": ^id (id o) {
                if (![o isKindOfClass:[NSSliderCell class]]) return nil;
                return @([(NSSliderCell *)o isVertical] ? NSAccessibilityOrientationVertical : NSAccessibilityOrientationHorizontal);
            },
            @"accessibilityNumberOfCharacters": ^id (id o) { NSString *t = CellText(o); return t ? @(t.length) : nil; },
            @"accessibilityVisibleCharacterRange": ^id (id o) {
                NSString *t = CellText(o);
                return t ? [NSValue valueWithRange:NSMakeRange(0, t.length)] : nil;
            },
            @"accessibilityParent": ^id (id o) {
                if ([o isKindOfClass:[NSWindow class]] || [o isKindOfClass:[NSMenu class]]) return [NSApplication sharedApplication];
                if ([o isKindOfClass:[NSMenuItem class]]) return [(NSMenuItem *)o menu];
                if ([o isKindOfClass:[NSView class]]) return ViewParent(o);
                NSView *view = ControlView(o);
                return view.window ? view : nil;
            },
            @"accessibilityChildren": ^id (id o) {
                if ([o isKindOfClass:[NSView class]]) return ViewChildren(o);
                if ([o isKindOfClass:[NSWindow class]]) {
                    NSView *content = [(NSWindow *)o contentView];
                    return content ? ([content isAccessibilityElement] ? @[ content ] : ViewChildren(content)) : @[];
                }
                if ([o isKindOfClass:[NSMenu class]]) return [(NSMenu *)o itemArray];
                if ([o isKindOfClass:[NSMenuItem class]]) {
                    NSMenu *submenu = [(NSMenuItem *)o submenu];
                    return submenu ? @[ submenu ] : @[];
                }
                if ([o isKindOfClass:[NSApplication class]]) return [o accessibilityWindows];
                return nil;
            },
            @"accessibilityChildrenInNavigationOrder": ^id (id o) { return [o accessibilityChildren]; },
            @"accessibilityWindows": ^id (id o) {
                if (![o isKindOfClass:[NSApplication class]]) return nil;
                NSMutableArray *shown = [NSMutableArray array];
                for (NSWindow *window in [(NSApplication *)o windows]) if (window.isVisible) [shown addObject:window];
                return shown;
            },
            @"accessibilityWindow": ^id (id o) { return [o isKindOfClass:[NSWindow class]] ? nil : WindowOf(o); },
            @"accessibilityTopLevelUIElement": ^id (id o) { return [o isKindOfClass:[NSWindow class]] ? nil : WindowOf(o); },
            @"accessibilityMain": ^id (id o) { return [o isKindOfClass:[NSWindow class]] ? @([(NSWindow *)o isMainWindow]) : nil; },
            @"accessibilityMinimized": ^id (id o) { return [o isKindOfClass:[NSWindow class]] ? @([(NSWindow *)o isMiniaturized]) : nil; },
            @"accessibilityModal": ^id (id o) {
                return [o isKindOfClass:[NSWindow class]] ? @([NSApplication sharedApplication].modalWindow == o) : nil;
            },
            @"accessibilityFocused": ^id (id o) {
                if ([o isKindOfClass:[NSWindow class]]) return @([(NSWindow *)o isKeyWindow]);
                if ([o isKindOfClass:[NSView class]]) return @([(NSView *)o window].firstResponder == o);
                return nil;
            },
            @"accessibilityFrame": ^id (id o) {
                if ([o isKindOfClass:[NSWindow class]]) return [NSValue valueWithRect:[(NSWindow *)o frame]];
                NSView *view = [o isKindOfClass:[NSView class]] ? o : ControlView(o);
                if (view.window) return [NSValue valueWithRect:NSAccessibilityFrameInView(view, view.bounds)];
                return nil;
            },
        };
    });
    id _Nullable (^answer)(id) = answers[key];
    return answer ? answer(object) : nil;
}

#pragma mark - The state every responder, cell, menu, item and element keeps

static void StoreCopy(id object, NSString *key, id _Nullable value) { Store(object, key, [value copy]); }

// Each property keeps what it is told and otherwise answers what the
// object is, through Derived.

#define AX_OBJECT(getter, setter, key, store) \
    - (nullable id)getter { id value = Stored(self, key); return value ?: Derived(self, key); } \
    - (void)setter:(nullable id)value { store(self, key, value); }

#define AX_FLAG(getter, setter, key) \
    - (BOOL)getter { NSNumber *value = Stored(self, key) ?: Derived(self, key); return value.boolValue; } \
    - (void)setter:(BOOL)value { Store(self, key, @(value)); }

#define AX_INTEGER(type, getter, setter, key) \
    - (type)getter { NSNumber *value = Stored(self, key) ?: Derived(self, key); return (type)value.integerValue; } \
    - (void)setter:(type)value { Store(self, key, @(value)); }

#define AX_FLOAT(getter, setter, key) \
    - (float)getter { NSNumber *value = Stored(self, key) ?: Derived(self, key); return value.floatValue; } \
    - (void)setter:(float)value { Store(self, key, @(value)); }

#define AX_STRUCT(type, reader, maker, getter, setter, key) \
    - (type)getter { NSValue *value = Stored(self, key) ?: Derived(self, key); type answer = {0}; if (value) answer = value.reader; return answer; } \
    - (void)setter:(type)value { Store(self, key, [NSValue maker:value]); }

/// Holds the accessors that are given to each class that keeps the state.
@interface _AppKitAccessibilityState : NSObject
@end

@implementation _AppKitAccessibilityState

/// Gives each class the accessors it does not define itself.
+ (void)load {
    unsigned int count = 0;
    Method *methods = class_copyMethodList(self, &count);
    for (Class target in @[ [NSResponder class], [NSCell class], [NSMenu class], [NSMenuItem class], [NSSliderAccessory class],
                            [NSAccessibilityElement class] ]) {
        for (unsigned int index = 0; index < count; index++) {
            class_addMethod(target, method_getName(methods[index]), method_getImplementation(methods[index]),
                            method_getTypeEncoding(methods[index]));
        }
    }
    free(methods);
}

AX_FLAG(isAccessibilityElement, setAccessibilityElement, @"accessibilityElement")
AX_STRUCT(NSRect, rectValue, valueWithRect, accessibilityFrame, setAccessibilityFrame, @"accessibilityFrame")
AX_FLAG(isAccessibilityFocused, setAccessibilityFocused, @"accessibilityFocused")
AX_STRUCT(NSPoint, pointValue, valueWithPoint, accessibilityActivationPoint, setAccessibilityActivationPoint, @"accessibilityActivationPoint")
AX_OBJECT(accessibilityTopLevelUIElement, setAccessibilityTopLevelUIElement, @"accessibilityTopLevelUIElement", StoreWeakly)
AX_OBJECT(accessibilityURL, setAccessibilityURL, @"accessibilityURL", StoreCopy)
AX_OBJECT(accessibilityValue, setAccessibilityValue, @"accessibilityValue", Store)
AX_OBJECT(accessibilityValueDescription, setAccessibilityValueDescription, @"accessibilityValueDescription", StoreCopy)
AX_OBJECT(accessibilityVisibleChildren, setAccessibilityVisibleChildren, @"accessibilityVisibleChildren", StoreCopy)
AX_OBJECT(accessibilitySubrole, setAccessibilitySubrole, @"accessibilitySubrole", StoreCopy)
AX_OBJECT(accessibilityTitle, setAccessibilityTitle, @"accessibilityTitle", StoreCopy)
AX_OBJECT(accessibilityTitleUIElement, setAccessibilityTitleUIElement, @"accessibilityTitleUIElement", StoreWeakly)
AX_OBJECT(accessibilityNextContents, setAccessibilityNextContents, @"accessibilityNextContents", StoreCopy)
AX_INTEGER(NSAccessibilityOrientation, accessibilityOrientation, setAccessibilityOrientation, @"accessibilityOrientation")
AX_OBJECT(accessibilityOverflowButton, setAccessibilityOverflowButton, @"accessibilityOverflowButton", Store)
AX_OBJECT(accessibilityParent, setAccessibilityParent, @"accessibilityParent", StoreWeakly)
AX_OBJECT(accessibilityPlaceholderValue, setAccessibilityPlaceholderValue, @"accessibilityPlaceholderValue", StoreCopy)
AX_OBJECT(accessibilityPreviousContents, setAccessibilityPreviousContents, @"accessibilityPreviousContents", StoreCopy)
AX_OBJECT(accessibilityRole, setAccessibilityRole, @"accessibilityRole", StoreCopy)
AX_OBJECT(accessibilityRoleDescription, setAccessibilityRoleDescription, @"accessibilityRoleDescription", StoreCopy)
AX_OBJECT(accessibilitySearchButton, setAccessibilitySearchButton, @"accessibilitySearchButton", Store)
AX_OBJECT(accessibilitySearchMenu, setAccessibilitySearchMenu, @"accessibilitySearchMenu", Store)
AX_FLAG(isAccessibilitySelected, setAccessibilitySelected, @"accessibilitySelected")
AX_OBJECT(accessibilitySelectedChildren, setAccessibilitySelectedChildren, @"accessibilitySelectedChildren", StoreCopy)
AX_OBJECT(accessibilityServesAsTitleForUIElements, setAccessibilityServesAsTitleForUIElements, @"accessibilityServesAsTitleForUIElements", StoreCopy)
AX_OBJECT(accessibilityShownMenu, setAccessibilityShownMenu, @"accessibilityShownMenu", Store)
AX_OBJECT(accessibilityMinValue, setAccessibilityMinValue, @"accessibilityMinValue", Store)
AX_OBJECT(accessibilityMaxValue, setAccessibilityMaxValue, @"accessibilityMaxValue", Store)
AX_OBJECT(accessibilityLinkedUIElements, setAccessibilityLinkedUIElements, @"accessibilityLinkedUIElements", StoreCopy)
AX_OBJECT(accessibilityWindow, setAccessibilityWindow, @"accessibilityWindow", StoreWeakly)
AX_OBJECT(accessibilityIdentifier, setAccessibilityIdentifier, @"accessibilityIdentifier", StoreCopy)
AX_OBJECT(accessibilityHelp, setAccessibilityHelp, @"accessibilityHelp", StoreCopy)
AX_OBJECT(accessibilityFilename, setAccessibilityFilename, @"accessibilityFilename", StoreCopy)
AX_FLAG(isAccessibilityExpanded, setAccessibilityExpanded, @"accessibilityExpanded")
AX_FLAG(isAccessibilityEdited, setAccessibilityEdited, @"accessibilityEdited")
AX_FLAG(isAccessibilityEnabled, setAccessibilityEnabled, @"accessibilityEnabled")
AX_OBJECT(accessibilityChildren, setAccessibilityChildren, @"accessibilityChildren", StoreCopy)
AX_OBJECT(accessibilityChildrenInNavigationOrder, setAccessibilityChildrenInNavigationOrder, @"accessibilityChildrenInNavigationOrder", StoreCopy)
AX_OBJECT(accessibilityClearButton, setAccessibilityClearButton, @"accessibilityClearButton", Store)
AX_OBJECT(accessibilityCancelButton, setAccessibilityCancelButton, @"accessibilityCancelButton", Store)
AX_FLAG(isAccessibilityProtectedContent, setAccessibilityProtectedContent, @"accessibilityProtectedContent")
AX_OBJECT(accessibilityContents, setAccessibilityContents, @"accessibilityContents", StoreCopy)
AX_OBJECT(accessibilityLabel, setAccessibilityLabel, @"accessibilityLabel", StoreCopy)
AX_FLAG(isAccessibilityAlternateUIVisible, setAccessibilityAlternateUIVisible, @"accessibilityAlternateUIVisible")
AX_OBJECT(accessibilitySharedFocusElements, setAccessibilitySharedFocusElements, @"accessibilitySharedFocusElements", StoreCopy)
AX_FLAG(isAccessibilityRequired, setAccessibilityRequired, @"accessibilityRequired")
AX_OBJECT(accessibilityCustomRotors, setAccessibilityCustomRotors, @"accessibilityCustomRotors", StoreCopy)
AX_OBJECT(accessibilityUserInputLabels, setAccessibilityUserInputLabels, @"accessibilityUserInputLabels", StoreCopy)
AX_OBJECT(accessibilityAttributedUserInputLabels, setAccessibilityAttributedUserInputLabels, @"accessibilityAttributedUserInputLabels", StoreCopy)
AX_OBJECT(accessibilityApplicationFocusedUIElement, setAccessibilityApplicationFocusedUIElement, @"accessibilityApplicationFocusedUIElement", Store)
AX_OBJECT(accessibilityMainWindow, setAccessibilityMainWindow, @"accessibilityMainWindow", Store)
AX_FLAG(isAccessibilityHidden, setAccessibilityHidden, @"accessibilityHidden")
AX_FLAG(isAccessibilityFrontmost, setAccessibilityFrontmost, @"accessibilityFrontmost")
AX_OBJECT(accessibilityFocusedWindow, setAccessibilityFocusedWindow, @"accessibilityFocusedWindow", Store)
AX_OBJECT(accessibilityWindows, setAccessibilityWindows, @"accessibilityWindows", StoreCopy)
AX_OBJECT(accessibilityExtrasMenuBar, setAccessibilityExtrasMenuBar, @"accessibilityExtrasMenuBar", StoreWeakly)
AX_OBJECT(accessibilityMenuBar, setAccessibilityMenuBar, @"accessibilityMenuBar", StoreWeakly)
AX_OBJECT(accessibilityColumnTitles, setAccessibilityColumnTitles, @"accessibilityColumnTitles", StoreCopy)
AX_FLAG(isAccessibilityOrderedByRow, setAccessibilityOrderedByRow, @"accessibilityOrderedByRow")
AX_INTEGER(NSAccessibilityUnits, accessibilityHorizontalUnits, setAccessibilityHorizontalUnits, @"accessibilityHorizontalUnits")
AX_INTEGER(NSAccessibilityUnits, accessibilityVerticalUnits, setAccessibilityVerticalUnits, @"accessibilityVerticalUnits")
AX_OBJECT(accessibilityHorizontalUnitDescription, setAccessibilityHorizontalUnitDescription, @"accessibilityHorizontalUnitDescription", StoreCopy)
AX_OBJECT(accessibilityVerticalUnitDescription, setAccessibilityVerticalUnitDescription, @"accessibilityVerticalUnitDescription", StoreCopy)
AX_OBJECT(accessibilityHandles, setAccessibilityHandles, @"accessibilityHandles", StoreCopy)
AX_OBJECT(accessibilityWarningValue, setAccessibilityWarningValue, @"accessibilityWarningValue", Store)
AX_OBJECT(accessibilityCriticalValue, setAccessibilityCriticalValue, @"accessibilityCriticalValue", Store)
AX_FLAG(isAccessibilityDisclosed, setAccessibilityDisclosed, @"accessibilityDisclosed")
AX_OBJECT(accessibilityDisclosedByRow, setAccessibilityDisclosedByRow, @"accessibilityDisclosedByRow", StoreWeakly)
AX_OBJECT(accessibilityDisclosedRows, setAccessibilityDisclosedRows, @"accessibilityDisclosedRows", Store)
AX_INTEGER(NSInteger, accessibilityDisclosureLevel, setAccessibilityDisclosureLevel, @"accessibilityDisclosureLevel")
AX_OBJECT(accessibilityMarkerUIElements, setAccessibilityMarkerUIElements, @"accessibilityMarkerUIElements", StoreCopy)
AX_OBJECT(accessibilityMarkerValues, setAccessibilityMarkerValues, @"accessibilityMarkerValues", Store)
AX_OBJECT(accessibilityMarkerGroupUIElement, setAccessibilityMarkerGroupUIElement, @"accessibilityMarkerGroupUIElement", Store)
AX_INTEGER(NSAccessibilityUnits, accessibilityUnits, setAccessibilityUnits, @"accessibilityUnits")
AX_OBJECT(accessibilityUnitDescription, setAccessibilityUnitDescription, @"accessibilityUnitDescription", StoreCopy)
AX_INTEGER(NSAccessibilityRulerMarkerType, accessibilityRulerMarkerType, setAccessibilityRulerMarkerType, @"accessibilityRulerMarkerType")
AX_OBJECT(accessibilityMarkerTypeDescription, setAccessibilityMarkerTypeDescription, @"accessibilityMarkerTypeDescription", StoreCopy)
AX_OBJECT(accessibilityHorizontalScrollBar, setAccessibilityHorizontalScrollBar, @"accessibilityHorizontalScrollBar", Store)
AX_OBJECT(accessibilityVerticalScrollBar, setAccessibilityVerticalScrollBar, @"accessibilityVerticalScrollBar", Store)
AX_OBJECT(accessibilityAllowedValues, setAccessibilityAllowedValues, @"accessibilityAllowedValues", StoreCopy)
AX_OBJECT(accessibilityLabelUIElements, setAccessibilityLabelUIElements, @"accessibilityLabelUIElements", StoreCopy)
AX_FLOAT(accessibilityLabelValue, setAccessibilityLabelValue, @"accessibilityLabelValue")
AX_OBJECT(accessibilitySplitters, setAccessibilitySplitters, @"accessibilitySplitters", StoreCopy)
AX_OBJECT(accessibilityDecrementButton, setAccessibilityDecrementButton, @"accessibilityDecrementButton", Store)
AX_OBJECT(accessibilityIncrementButton, setAccessibilityIncrementButton, @"accessibilityIncrementButton", Store)
AX_OBJECT(accessibilityTabs, setAccessibilityTabs, @"accessibilityTabs", StoreCopy)
AX_OBJECT(accessibilityHeader, setAccessibilityHeader, @"accessibilityHeader", Store)
AX_INTEGER(NSInteger, accessibilityColumnCount, setAccessibilityColumnCount, @"accessibilityColumnCount")
AX_INTEGER(NSInteger, accessibilityRowCount, setAccessibilityRowCount, @"accessibilityRowCount")
AX_INTEGER(NSInteger, accessibilityIndex, setAccessibilityIndex, @"accessibilityIndex")
AX_OBJECT(accessibilityColumns, setAccessibilityColumns, @"accessibilityColumns", StoreCopy)
AX_OBJECT(accessibilityRows, setAccessibilityRows, @"accessibilityRows", StoreCopy)
AX_OBJECT(accessibilityVisibleRows, setAccessibilityVisibleRows, @"accessibilityVisibleRows", StoreCopy)
AX_OBJECT(accessibilitySelectedRows, setAccessibilitySelectedRows, @"accessibilitySelectedRows", StoreCopy)
AX_OBJECT(accessibilityVisibleColumns, setAccessibilityVisibleColumns, @"accessibilityVisibleColumns", StoreCopy)
AX_OBJECT(accessibilitySelectedColumns, setAccessibilitySelectedColumns, @"accessibilitySelectedColumns", StoreCopy)
AX_INTEGER(NSAccessibilitySortDirection, accessibilitySortDirection, setAccessibilitySortDirection, @"accessibilitySortDirection")
AX_OBJECT(accessibilityRowHeaderUIElements, setAccessibilityRowHeaderUIElements, @"accessibilityRowHeaderUIElements", StoreCopy)
AX_OBJECT(accessibilitySelectedCells, setAccessibilitySelectedCells, @"accessibilitySelectedCells", StoreCopy)
AX_OBJECT(accessibilityVisibleCells, setAccessibilityVisibleCells, @"accessibilityVisibleCells", StoreCopy)
AX_OBJECT(accessibilityColumnHeaderUIElements, setAccessibilityColumnHeaderUIElements, @"accessibilityColumnHeaderUIElements", StoreCopy)
AX_STRUCT(NSRange, rangeValue, valueWithRange, accessibilityRowIndexRange, setAccessibilityRowIndexRange, @"accessibilityRowIndexRange")
AX_STRUCT(NSRange, rangeValue, valueWithRange, accessibilityColumnIndexRange, setAccessibilityColumnIndexRange, @"accessibilityColumnIndexRange")
AX_INTEGER(NSInteger, accessibilityInsertionPointLineNumber, setAccessibilityInsertionPointLineNumber, @"accessibilityInsertionPointLineNumber")
AX_STRUCT(NSRange, rangeValue, valueWithRange, accessibilitySharedCharacterRange, setAccessibilitySharedCharacterRange, @"accessibilitySharedCharacterRange")
AX_OBJECT(accessibilitySharedTextUIElements, setAccessibilitySharedTextUIElements, @"accessibilitySharedTextUIElements", StoreCopy)
AX_STRUCT(NSRange, rangeValue, valueWithRange, accessibilityVisibleCharacterRange, setAccessibilityVisibleCharacterRange, @"accessibilityVisibleCharacterRange")
AX_INTEGER(NSInteger, accessibilityNumberOfCharacters, setAccessibilityNumberOfCharacters, @"accessibilityNumberOfCharacters")
AX_OBJECT(accessibilitySelectedText, setAccessibilitySelectedText, @"accessibilitySelectedText", StoreCopy)
AX_STRUCT(NSRange, rangeValue, valueWithRange, accessibilitySelectedTextRange, setAccessibilitySelectedTextRange, @"accessibilitySelectedTextRange")
AX_OBJECT(accessibilitySelectedTextRanges, setAccessibilitySelectedTextRanges, @"accessibilitySelectedTextRanges", StoreCopy)
AX_OBJECT(accessibilityToolbarButton, setAccessibilityToolbarButton, @"accessibilityToolbarButton", Store)
AX_FLAG(isAccessibilityModal, setAccessibilityModal, @"accessibilityModal")
AX_OBJECT(accessibilityProxy, setAccessibilityProxy, @"accessibilityProxy", Store)
AX_FLAG(isAccessibilityMain, setAccessibilityMain, @"accessibilityMain")
AX_OBJECT(accessibilityFullScreenButton, setAccessibilityFullScreenButton, @"accessibilityFullScreenButton", Store)
AX_OBJECT(accessibilityGrowArea, setAccessibilityGrowArea, @"accessibilityGrowArea", Store)
AX_OBJECT(accessibilityDocument, setAccessibilityDocument, @"accessibilityDocument", StoreCopy)
AX_OBJECT(accessibilityDefaultButton, setAccessibilityDefaultButton, @"accessibilityDefaultButton", Store)
AX_OBJECT(accessibilityCloseButton, setAccessibilityCloseButton, @"accessibilityCloseButton", Store)
AX_OBJECT(accessibilityZoomButton, setAccessibilityZoomButton, @"accessibilityZoomButton", Store)
AX_OBJECT(accessibilityMinimizeButton, setAccessibilityMinimizeButton, @"accessibilityMinimizeButton", Store)
AX_FLAG(isAccessibilityMinimized, setAccessibilityMinimized, @"accessibilityMinimized")
AX_OBJECT(accessibilityCustomActions, setAccessibilityCustomActions, @"accessibilityCustomActions", StoreCopy)

#pragma mark Layout areas

/// Layout areas place nothing of their own: a point or size is the same in
/// both spaces.
/// QUIRK: on macOS 27.0.1 a plain view answered the zero point and size;
/// pinned by AccessibilityStateTests.
- (NSPoint)accessibilityLayoutPointForScreenPoint:(NSPoint)point { return NSZeroPoint; }
- (NSSize)accessibilityLayoutSizeForScreenSize:(NSSize)size { return NSZeroSize; }
- (NSPoint)accessibilityScreenPointForLayoutPoint:(NSPoint)point { return NSZeroPoint; }
- (NSSize)accessibilityScreenSizeForLayoutSize:(NSSize)size { return NSZeroSize; }

/// No cells: tables answer for their own.
- (nullable id)accessibilityCellForColumn:(NSInteger)column row:(NSInteger)row { return nil; }

#pragma mark Text

// QUIRK: on macOS 27.0.1 only the system's text field cells answered for
// their text, and only those that could be typed in for lines; other
// objects answered nil and empty ranges, whatever their value. Pinned by
// AccessibilityStateTests.

- (nullable NSString *)accessibilityStringForRange:(NSRange)range {
    NSString *text = CellText(self);
    return text ? [Support() substring:text range:range] : nil;
}

- (nullable NSAttributedString *)accessibilityAttributedStringForRange:(NSRange)range {
    NSString *part = [self accessibilityStringForRange:range];
    return part ? [[NSAttributedString alloc] initWithString:part] : nil;
}

- (nullable NSData *)accessibilityRTFForRange:(NSRange)range {
    NSAttributedString *part = [self accessibilityAttributedStringForRange:range];
    if (!part) return nil;
    return [part RTFFromRange:NSMakeRange(0, part.length) documentAttributes:@{}];
}

- (NSRange)accessibilityRangeForIndex:(NSInteger)index {
    NSString *text = CellText(self);
    return text ? [Support() composedRangeAt:index in:text] : NSMakeRange(0, 0);
}

/// The whole text, which has one style here.
- (NSRange)accessibilityStyleRangeForIndex:(NSInteger)index {
    NSString *text = CellText(self);
    return text && index >= 0 && (NSUInteger)index < text.length ? NSMakeRange(0, text.length) : NSMakeRange(0, 0);
}

- (NSRange)accessibilityRangeForLine:(NSInteger)line {
    return IsEditableText(self) ? [Support() rangeForLine:line in:CellText(self)] : NSMakeRange(0, 0);
}

- (NSInteger)accessibilityLineForIndex:(NSInteger)index {
    return IsEditableText(self) ? [Support() lineForIndex:index in:CellText(self)] : 0;
}

/// Positions on screen are not tracked for text here.
- (NSRange)accessibilityRangeForPosition:(NSPoint)point { return NSMakeRange(0, 0); }
- (NSRect)accessibilityFrameForRange:(NSRange)range { return NSZeroRect; }

#pragma mark Actions

// QUIRK: on macOS 27.0.1 the system's objects did what each action asks
// (a check box changed state, a slider moved by a twentieth of its range)
// and still answered NO; pinned by AccessibilityStateTests.

- (BOOL)accessibilityPerformPress {
    if ([self isKindOfClass:[NSMenuItem class]]) {
        NSMenuItem *item = (NSMenuItem *)self;
        if ([item isAccessibilityEnabled] && item.menu) [item.menu performActionForItemAtIndex:[item.menu indexOfItem:item]];
    } else if ([self isKindOfClass:[NSControl class]]) {
        [(NSControl *)self performClick:nil];
    } else if ([self isKindOfClass:[NSButtonCell class]]) {
        NSButtonCell *cell = (NSButtonCell *)self;
        if ([cell.controlView isKindOfClass:[NSControl class]]) [(NSControl *)cell.controlView performClick:nil];
        else if (cell.isEnabled) [cell setNextState];
    }
    return NO;
}

- (BOOL)accessibilityPerformPick { return [self accessibilityPerformPress]; }

/// Moves a slider by a twentieth of its range, or a stepper by its step,
/// up or down, and tells the control's target.
static void Step(id object, int direction) {
    if (![object isKindOfClass:[NSSliderCell class]] && ![object isKindOfClass:[NSStepperCell class]]) return;
    NSActionCell *cell = object;
    double minimum = [(NSSliderCell *)cell minValue], maximum = [(NSSliderCell *)cell maxValue];
    double step = [cell isKindOfClass:[NSStepperCell class]] ? [(NSStepperCell *)cell increment]
                                                               : [Support() sliderStepWithMinimum:minimum maximum:maximum];
    double value = MIN(MAX(cell.doubleValue + direction * step, minimum), maximum);
    NSControl *control = [cell.controlView isKindOfClass:[NSControl class]] ? (NSControl *)cell.controlView : nil;
    if (control) {
        control.doubleValue = value;
        [control sendAction:control.action to:control.target];
    } else {
        cell.doubleValue = value;
    }
}

- (BOOL)accessibilityPerformIncrement { Step(self, 1); return NO; }
- (BOOL)accessibilityPerformDecrement { Step(self, -1); return NO; }

- (BOOL)accessibilityPerformCancel {
    if ([self isKindOfClass:[NSMenu class]]) [(NSMenu *)self cancelTracking];
    if ([self isKindOfClass:[NSMenuItem class]]) [[(NSMenuItem *)self menu] cancelTracking];
    return NO;
}

- (BOOL)accessibilityPerformRaise {
    if ([self isKindOfClass:[NSWindow class]]) [(NSWindow *)self orderFront:nil];
    return NO;
}

/// The rest have nothing to do on their own.
- (BOOL)accessibilityPerformConfirm { return NO; }
- (BOOL)accessibilityPerformDelete { return NO; }
- (BOOL)accessibilityPerformShowAlternateUI { return NO; }
- (BOOL)accessibilityPerformShowDefaultUI { return NO; }
- (BOOL)accessibilityPerformShowMenu { return NO; }

/// Every member may be used.
- (BOOL)isAccessibilitySelectorAllowed:(SEL)selector { return YES; }

@end

#pragma mark - Colours

@implementation NSColor (NSAccessibilityColorConformance)

/// The words for the colour, from its sRGB components; nil for a colour
/// that has none, such as a pattern.
- (NSString *)accessibilityName {
    NSColor *converted = [self colorUsingColorSpace:[NSColorSpace sRGBColorSpace]];
    if (!converted) return nil;
    return [Support() colorNameWithRed:converted.redComponent green:converted.greenComponent
                                  blue:converted.blueComponent alpha:converted.alphaComponent];
}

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

/// The actions that go with the object's role.
- (NSArray<NSAccessibilityActionName> *)accessibilityActionNames {
    if (![self respondsToSelector:@selector(accessibilityRole)]) return @[];
    return [Support() actionsForRole:[(id)self accessibilityRole]];
}

/// Does the action through the matching perform method, when the object has
/// one.
- (void)accessibilityPerformAction:(NSAccessibilityActionName)action {
    static NSDictionary<NSString *, NSString *> *performers;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        performers = @{
            NSAccessibilityPressAction: @"accessibilityPerformPress",
            NSAccessibilityPickAction: @"accessibilityPerformPick",
            NSAccessibilityIncrementAction: @"accessibilityPerformIncrement",
            NSAccessibilityDecrementAction: @"accessibilityPerformDecrement",
            NSAccessibilityCancelAction: @"accessibilityPerformCancel",
            NSAccessibilityConfirmAction: @"accessibilityPerformConfirm",
            NSAccessibilityRaiseAction: @"accessibilityPerformRaise",
            NSAccessibilityDeleteAction: @"accessibilityPerformDelete",
            NSAccessibilityShowMenuAction: @"accessibilityPerformShowMenu",
            NSAccessibilityShowAlternateUIAction: @"accessibilityPerformShowAlternateUI",
            NSAccessibilityShowDefaultUIAction: @"accessibilityPerformShowDefaultUI",
        };
    });
    SEL selector = NSSelectorFromString(performers[action] ?: @"");
    if (performers[action] && [self respondsToSelector:selector]) {
        ((BOOL (*)(id, SEL))objc_msgSend)(self, selector);
    }
}

/// Whether assistive technology may change the attribute: the value and
/// the focus as the role allows, nothing else.
- (BOOL)accessibilityIsAttributeSettable:(NSAccessibilityAttributeName)attribute {
    if (![self respondsToSelector:@selector(accessibilityRole)]) return NO;
    NSString *role = [(id)self accessibilityRole];
    if ([attribute isEqualToString:NSAccessibilityValueAttribute]) return [Support() valueIsSettableForRole:role];
    if ([attribute isEqualToString:NSAccessibilityFocusedAttribute]) return [Support() focusIsSettableForRole:role];
    return NO;
}

/// Sets the property the attribute stands for, when there is one.
- (void)accessibilitySetValue:(nullable id)value forAttribute:(NSAccessibilityAttributeName)attribute {
    NSString *getter = AttributeGetters()[attribute];
    if (!getter || ![self respondsToSelector:NSSelectorFromString(getter)]) return;
    NSString *key = getter;
    if ([key hasPrefix:@"is"]) {
        key = [[[key substringWithRange:NSMakeRange(2, 1)] lowercaseString] stringByAppendingString:[key substringFromIndex:3]];
    }
    [self setValue:value forKey:key];
}

/// The text attributes that take a parameter, for objects that answer for
/// their text.
- (NSArray<NSAccessibilityParameterizedAttributeName> *)accessibilityParameterizedAttributeNames {
    if (!CellText(self)) return @[];
    return @[ NSAccessibilityLineForIndexParameterizedAttribute, NSAccessibilityRangeForLineParameterizedAttribute,
              NSAccessibilityStringForRangeParameterizedAttribute, NSAccessibilityRangeForPositionParameterizedAttribute,
              NSAccessibilityRangeForIndexParameterizedAttribute, NSAccessibilityBoundsForRangeParameterizedAttribute,
              NSAccessibilityRTFForRangeParameterizedAttribute, NSAccessibilityStyleRangeForIndexParameterizedAttribute,
              NSAccessibilityAttributedStringForRangeParameterizedAttribute ];
}

/// The answer of the matching text method, with the parameter unwrapped
/// and the answer wrapped as an object.
- (nullable id)accessibilityAttributeValue:(NSAccessibilityParameterizedAttributeName)attribute forParameter:(nullable id)parameter {
    if (!CellText(self)) return nil;
    id object = self;
    NSInteger number = [parameter respondsToSelector:@selector(integerValue)] ? [parameter integerValue] : 0;
    NSRange range = [parameter isKindOfClass:[NSValue class]] && strcmp([parameter objCType], @encode(NSRange)) == 0
        ? [parameter rangeValue] : NSMakeRange(0, 0);
    if ([attribute isEqualToString:NSAccessibilityLineForIndexParameterizedAttribute]) return @([object accessibilityLineForIndex:number]);
    if ([attribute isEqualToString:NSAccessibilityRangeForLineParameterizedAttribute]) return [NSValue valueWithRange:[object accessibilityRangeForLine:number]];
    if ([attribute isEqualToString:NSAccessibilityRangeForIndexParameterizedAttribute]) return [NSValue valueWithRange:[object accessibilityRangeForIndex:number]];
    if ([attribute isEqualToString:NSAccessibilityStyleRangeForIndexParameterizedAttribute]) return [NSValue valueWithRange:[object accessibilityStyleRangeForIndex:number]];
    if ([attribute isEqualToString:NSAccessibilityStringForRangeParameterizedAttribute]) return [object accessibilityStringForRange:range];
    if ([attribute isEqualToString:NSAccessibilityAttributedStringForRangeParameterizedAttribute]) return [object accessibilityAttributedStringForRange:range];
    if ([attribute isEqualToString:NSAccessibilityRTFForRangeParameterizedAttribute]) return [object accessibilityRTFForRange:range];
    if ([attribute isEqualToString:NSAccessibilityBoundsForRangeParameterizedAttribute]) return [NSValue valueWithRect:[object accessibilityFrameForRange:range]];
    if ([attribute isEqualToString:NSAccessibilityRangeForPositionParameterizedAttribute]) {
        NSPoint point = [parameter isKindOfClass:[NSValue class]] ? [parameter pointValue] : NSZeroPoint;
        return [NSValue valueWithRange:[object accessibilityRangeForPosition:point]];
    }
    return nil;
}

/// The words for the action.
- (nullable NSString *)accessibilityActionDescription:(NSAccessibilityActionName)action {
    return NSAccessibilityActionDescription(action);
}

/// Where the child is among the object's children; NSNotFound when it is
/// not one.
- (NSUInteger)accessibilityIndexOfChild:(id)child {
    id children = [self accessibilityAttributeValue:NSAccessibilityChildrenAttribute];
    return [children isKindOfClass:[NSArray class]] ? [(NSArray *)children indexOfObject:child] : NSNotFound;
}

/// How many values the array attribute has; 0 for any other.
- (NSUInteger)accessibilityArrayAttributeCount:(NSAccessibilityAttributeName)attribute {
    id values = [self accessibilityAttributeValue:attribute];
    return [values isKindOfClass:[NSArray class]] ? [(NSArray *)values count] : 0;
}

/// Up to the count of the array attribute's values from the index; none
/// past the end.
- (NSArray *)accessibilityArrayAttributeValues:(NSAccessibilityAttributeName)attribute index:(NSUInteger)index maxCount:(NSUInteger)maxCount {
    id values = [self accessibilityAttributeValue:attribute];
    if (![values isKindOfClass:[NSArray class]] || index >= [(NSArray *)values count]) return @[];
    NSUInteger length = MIN(maxCount, [(NSArray *)values count] - index);
    return [(NSArray *)values subarrayWithRange:NSMakeRange(index, length)];
}

/// No: no assistive technology is told when objects go.
- (BOOL)accessibilityNotifiesWhenDestroyed { return NO; }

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
    if (!inParent || !parent) return FrameValue(self, @"accessibilityFrame", NULL);
    NSRect local = self.accessibilityFrameInParentSpace;
    if ([parent isKindOfClass:[NSView class]]) return NSAccessibilityFrameInView(parent, local);
    NSPoint origin = [parent respondsToSelector:@selector(accessibilityFrame)] ? [parent accessibilityFrame].origin : NSZeroPoint;
    return NSMakeRect(origin.x + local.origin.x, origin.y + local.origin.y, local.size.width, local.size.height);
}

- (void)setAccessibilityFrame:(NSRect)frame {
    Store(self, @"accessibilityFrame", [NSValue valueWithRect:frame]);
    SetFlag(self, @"framedInParent", NO);
}

- (NSRect)accessibilityFrameInParentSpace { return FrameValue(self, @"frameInParentSpace", NULL); }

- (void)setAccessibilityFrameInParentSpace:(NSRect)frame {
    Store(self, @"frameInParentSpace", [NSValue valueWithRect:frame]);
    SetFlag(self, @"framedInParent", YES);
}

/// An element is one unless told otherwise.
- (BOOL)isAccessibilityElement { return Flag(self, @"accessibilityElement", YES); }

/// An element is not enabled until told so.
- (BOOL)isAccessibilityEnabled { return Flag(self, @"accessibilityEnabled", NO); }

@end

NS_ASSUME_NONNULL_END

#endif
