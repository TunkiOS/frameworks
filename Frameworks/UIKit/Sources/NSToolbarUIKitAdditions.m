// What UIKit adds to AppKit's toolbar and Touch Bar classes on Mac Catalyst.
// The classes are those of this repository's AppKit, which UIKit is linked
// to there. It is written in Objective-C because UIKit's Swift cannot name
// AppKit's classes.

#import <TargetConditionals.h>
#if TARGET_OS_MACCATALYST
#import <UIKit/UIKit.h>
#import <objc/runtime.h>

NSToolbarItemIdentifier NSToolbarPrimarySidebarTrackingSeparatorItemIdentifier = @"NSToolbarPrimarySidebarTrackingSeparatorItem";
NSToolbarItemIdentifier NSToolbarSupplementarySidebarTrackingSeparatorItemIdentifier = @"NSToolbarSupplementarySidebarTrackingSeparatorItem";

static const void *const UIKitMenuFormRepresentationKey = &UIKitMenuFormRepresentationKey;
static const void *const UIKitItemMenuKey = &UIKitItemMenuKey;
static const void *const UIKitToolbarActivityItemsKey = &UIKitToolbarActivityItemsKey;
static const void *const UIKitTouchBarActivityItemsKey = &UIKitTouchBarActivityItemsKey;

@interface UIBarButtonItem (UIKitToolbarItemContent)
// UIBarButtonItem+ToolbarItem.swift.
+ (nullable NSDictionary<NSString *, id> *)_compatToolbarItemContentFor:(nullable UIBarButtonItem *)item;
@end

@implementation NSToolbarItem (NSToolbarAdditions)

// QUIRK: beyond the documented title, image and system item, the toolbar item
// takes the name as its palette label and help text too; keeps the target
// only with an action; has a border when it has a picture, an action or a
// menu; is a menu toolbar item showing its indicator when the bar button item
// has a menu, whatever class was asked, and otherwise one of the class asked;
// does not follow the bar button item afterwards, nor its being disabled; a
// system item keeps its own name and picture whatever title and image it was
// given; an item with no title, image, action or menu gets an empty picture
// of one point, and so does no bar button item at all, which alone leaves the
// help text nil; and a space, the page curl and a system item of an unknown
// number raise an internal inconsistency exception.
// Observed by reading the items made from bar button items on Mac Catalyst
// 27.0, pinned by Tests/CatalystToolbarAdditions.m and ToolbarItemContentTests.
//
// A bar button item with a custom view gives the toolbar item that shows a
// view, as Apple documents since macOS 13. The system's cannot be made in a
// program with no running application, so nothing more of it is recorded,
// and nothing but the view is given to it here (ToolbarAdditionsTests.swift).
+ (instancetype)itemWithItemIdentifier:(NSToolbarItemIdentifier)itemIdentifier barButtonItem:(UIBarButtonItem *)barButtonItem {
    UIView *customView = barButtonItem.customView;
    if (customView) return [[NSUIViewToolbarItem alloc] initWithItemIdentifier:itemIdentifier uiView:customView];
    NSDictionary<NSString *, id> *content = [UIBarButtonItem _compatToolbarItemContentFor:barButtonItem];
    if (!content) {
        [NSException raise:NSInternalInconsistencyException
                    format:@"No toolbar item can be made from this bar button item: it is a space, a page curl, or a system item that is not known."];
    }
    UIMenu *menu = barButtonItem.menu;
    NSToolbarItem *item;
    if (menu) {
        NSMenuToolbarItem *menuItem = [[NSMenuToolbarItem alloc] initWithItemIdentifier:itemIdentifier];
        menuItem.itemMenu = menu;
        menuItem.showsIndicator = YES;
        item = menuItem;
    } else {
        item = [[self alloc] initWithItemIdentifier:itemIdentifier];
    }
    NSString *label = content[@"label"];
    item.label = label;
    item.paletteLabel = label;
    if (barButtonItem) item.toolTip = label;
    item.title = content[@"title"];
    item.image = content[@"image"];
    item.bordered = [content[@"bordered"] boolValue];
    if (barButtonItem.action) {
        item.target = barButtonItem.target;
        item.action = barButtonItem.action;
    }
    return item;
}

// QUIRK: nil until a representation is set, whatever the item's label and
// action, and the element set is copied once and that copy given back each
// time; observed on Mac Catalyst 27.0, pinned by Tests/CatalystToolbarAdditions.m.
- (UIMenuElement *)itemMenuFormRepresentation {
    return objc_getAssociatedObject(self, UIKitMenuFormRepresentationKey);
}

- (void)setItemMenuFormRepresentation:(UIMenuElement *)itemMenuFormRepresentation {
    objc_setAssociatedObject(self, UIKitMenuFormRepresentationKey, itemMenuFormRepresentation, OBJC_ASSOCIATION_COPY_NONATOMIC);
}

@end

@implementation NSUIViewToolbarItem {
    UIView *_view;
}

// QUIRK: an item cannot be made without an identifier; init raises NSInternalInconsistencyException, observed on Mac
// Catalyst 27.0, pinned by runMadeRaiseTests.
- (instancetype)init {
    [NSException raise:NSInternalInconsistencyException format:@"NSUIViewToolbarItem cannot be made with init; use initWithItemIdentifier:uiView:."];
    return [self initWithItemIdentifier:@""];
}

// Both accessors are written out, so that the runtime reports the property
// with no instance variable, as the system's does (Tests/CatalystToolbarAdditions.m).

- (instancetype)initWithItemIdentifier:(NSToolbarItemIdentifier)identifier uiView:(UIView *)uiView {
    self = [super initWithItemIdentifier:identifier];
    if (self) _view = uiView;
    return self;
}

- (UIView *)uiView { return _view; }

- (void)setUIView:(UIView *)uiView { _view = uiView; }

// The inherited initializer. The view is declared as never nil, so the item
// starts with an empty one. (The system's item cannot be made in a program
// with no running application, so what its own starts with is not recorded.)
- (instancetype)initWithItemIdentifier:(NSToolbarItemIdentifier)identifier {
    return [self initWithItemIdentifier:identifier uiView:[[UIView alloc] initWithFrame:CGRectZero]];
}

@end

@implementation NSMenuToolbarItem (NSToolbarAdditions)

// QUIRK: nil until a menu is set, though declared as never nil, and the menu
// set is copied once; observed on Mac Catalyst 27.0, pinned by
// Tests/CatalystToolbarAdditions.m.
- (UIMenu *)itemMenu {
    return objc_getAssociatedObject(self, UIKitItemMenuKey);
}

- (void)setItemMenu:(UIMenu *)itemMenu {
    objc_setAssociatedObject(self, UIKitItemMenuKey, itemMenu, OBJC_ASSOCIATION_COPY_NONATOMIC);
}

@end

@implementation NSSharingServicePickerToolbarItem (UIActivityItemsConfiguration)

- (id<UIActivityItemsConfigurationReading>)activityItemsConfiguration {
    return objc_getAssociatedObject(self, UIKitToolbarActivityItemsKey);
}

- (void)setActivityItemsConfiguration:(id<UIActivityItemsConfigurationReading>)activityItemsConfiguration {
    objc_setAssociatedObject(self, UIKitToolbarActivityItemsKey, activityItemsConfiguration, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

@end

@implementation NSSharingServicePickerTouchBarItem (UIActivityItemsConfiguration)

- (id<UIActivityItemsConfigurationReading>)activityItemsConfiguration {
    return objc_getAssociatedObject(self, UIKitTouchBarActivityItemsKey);
}

- (void)setActivityItemsConfiguration:(id<UIActivityItemsConfigurationReading>)activityItemsConfiguration {
    objc_setAssociatedObject(self, UIKitTouchBarActivityItemsKey, activityItemsConfiguration, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

@end

// The adoption alone: the Touch Bar itself is in UIResponderTouchBar.m.
@implementation UIResponder (NSTouchBarProvider)
@end

#endif
