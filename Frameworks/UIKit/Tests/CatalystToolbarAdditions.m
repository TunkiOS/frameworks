// What UIKit's additions to AppKit's toolbar and Touch Bar classes do on Mac
// Catalyst: the values the system's UIKit and AppKit gave on Mac Catalyst
// 27.0, in a program with no running application. This repository's UIKit
// does not have the additions yet (see "Missing" in the README), so
// Scripts/test-appkit-catalyst.sh compiles and runs this against the
// system's frameworks only; it is the record the additions are to be written
// from, and is to run against this repository's too once they exist.
//
// The system's NSUIViewToolbarItem cannot be made without a running
// application, so only its class is looked at here.
//
// The names the system gives its own bar button items follow the user's
// language, so they are compared with each other, never with a spelling.

#import <UIKit/UIKit.h>
#import <AppKit/AppKit.h>
#import <objc/runtime.h>
#include <stdio.h>
#include <string.h>

static int failures = 0;

static void check(BOOL condition, const char *message) {
    if (condition) return;
    fprintf(stderr, "FAIL: %s\n", message);
    failures++;
}

@interface ToolbarAdditionsTarget : NSObject
- (void)fire:(id)sender;
@end

@implementation ToolbarAdditionsTarget
- (void)fire:(id)sender {}
@end

static BOOL raises(UIBarButtonItem *barButtonItem) {
    @try {
        [NSToolbarItem itemWithItemIdentifier:@"org.example.space" barButtonItem:barButtonItem];
    } @catch (NSException *exception) {
        return [exception.name isEqualToString:NSInternalInconsistencyException];
    }
    return NO;
}

int main(void) {
    @autoreleasepool {
        ToolbarAdditionsTarget *target = [ToolbarAdditionsTarget new];
        UIImage *star = [UIImage systemImageNamed:@"star"];

        // A bar button item with a title, a target and an action.
        UIBarButtonItem *titled = [[UIBarButtonItem alloc] initWithTitle:@"Hello" style:UIBarButtonItemStylePlain target:target action:@selector(fire:)];
        NSToolbarItem *item = [NSToolbarItem itemWithItemIdentifier:@"org.example.titled" barButtonItem:titled];
        check([item isMemberOfClass:[NSToolbarItem class]] && [item.itemIdentifier isEqualToString:@"org.example.titled"], "the item is a plain toolbar item with the identifier given");
        check([item.label isEqualToString:@"Hello"] && [item.paletteLabel isEqualToString:@"Hello"] && [item.title isEqualToString:@"Hello"] && [item.toolTip isEqualToString:@"Hello"],
              "the bar button item's title is the label, the title and the help text");
        check(item.target == target && item.action == @selector(fire:), "the target and the action are the bar button item's");
        check(item.isBordered && item.image == nil, "an item with a title and an action has a border and no image");

        // A title and nothing else.
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.bare" barButtonItem:[[UIBarButtonItem alloc] initWithTitle:@"Bare" style:UIBarButtonItemStylePlain target:nil action:NULL]];
        check([item.label isEqualToString:@"Bare"] && [item.title isEqualToString:@"Bare"] && [item.toolTip isEqualToString:@"Bare"], "a title alone is the label, the title and the help text too");
        check(item.target == nil && item.action == NULL && !item.isBordered, "an item with a title and nothing else has no border");

        // An image, then an image and a title.
        UIBarButtonItem *pictured = [[UIBarButtonItem alloc] initWithImage:star style:UIBarButtonItemStylePlain target:target action:@selector(fire:)];
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.image" barButtonItem:pictured];
        check(item.image != nil && [item.label isEqualToString:@""] && [item.title isEqualToString:@""] && [item.toolTip isEqualToString:@""] && item.isBordered,
              "an image alone gives an item with an image, a border, and an empty label, title and help text");
        pictured.title = @"Both";
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.both" barButtonItem:pictured];
        check(item.image != nil && [item.label isEqualToString:@"Both"] && [item.toolTip isEqualToString:@"Both"] && [item.title isEqualToString:@""] && item.isBordered,
              "beside an image the title is the label and the help text, and the item's title is left empty");

        // The system's items: one drawn as a symbol, one as text.
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.add" barButtonItem:[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:target action:@selector(fire:)]];
        check(item.label.length > 0 && [item.toolTip isEqualToString:item.label] && [item.paletteLabel isEqualToString:item.label], "a system item's name is the label and the help text");
        check(item.image != nil && [item.title isEqualToString:@""] && item.isBordered && item.target == target && item.action == @selector(fire:),
              "a system item drawn as a symbol has that image, no title, a border, and the target and action");
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.edit" barButtonItem:[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemEdit target:target action:@selector(fire:)]];
        check(item.label.length > 0 && [item.title isEqualToString:item.label] && [item.toolTip isEqualToString:item.label] && item.image == nil,
              "a system item drawn as text has its name as label, title and help text, and no image");

        // What decides the border and the target.
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.idle" barButtonItem:[[UIBarButtonItem alloc] initWithImage:star style:UIBarButtonItemStylePlain target:nil action:NULL]];
        check(item.image != nil && item.isBordered && item.action == NULL, "an image with no action has a border all the same");
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.target" barButtonItem:[[UIBarButtonItem alloc] initWithTitle:@"Target" style:UIBarButtonItemStylePlain target:target action:NULL]];
        check(item.target == nil && item.action == NULL && !item.isBordered, "a target with no action is not taken, and gives no border");
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.action" barButtonItem:[[UIBarButtonItem alloc] initWithTitle:@"Action" style:UIBarButtonItemStylePlain target:nil action:@selector(fire:)]];
        check(item.target == nil && item.action == @selector(fire:) && item.isBordered, "an action with no target is taken, and gives a border");

        // The toolbar item is made once: it does not follow the bar button item.
        UIBarButtonItem *changing = [[UIBarButtonItem alloc] initWithTitle:@"Before" style:UIBarButtonItemStylePlain target:target action:@selector(fire:)];
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.changing" barButtonItem:changing];
        changing.title = @"After";
        check([item.label isEqualToString:@"Before"] && [item.title isEqualToString:@"Before"], "a later change of the bar button item's title is not taken");

        // A system item keeps its own name, and is a menu toolbar item when it has a menu.
        NSString *edit = [NSToolbarItem itemWithItemIdentifier:@"org.example.edit" barButtonItem:[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemEdit target:target action:@selector(fire:)]].label;
        UIBarButtonItem *retitled = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemEdit target:target action:@selector(fire:)];
        retitled.title = @"Mine";
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.retitled" barButtonItem:retitled];
        check([item.label isEqualToString:edit] && [item.title isEqualToString:edit], "a system item given a title keeps its own name");
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.idleedit" barButtonItem:[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemEdit target:nil action:NULL]];
        check(!item.isBordered, "a system item drawn as text has no border without an action");
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.idleadd" barButtonItem:[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:nil action:NULL]];
        check(item.isBordered, "and one drawn as a symbol has one");
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.addmenu" barButtonItem:[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd menu:[UIMenu menuWithTitle:@"More" children:@[]]]];
        check([item isMemberOfClass:[NSMenuToolbarItem class]] && item.image != nil && item.label.length > 0 && [item.title isEqualToString:@""],
              "a system item with a menu is a menu toolbar item with the system item's image and name");

        // Spaces are not items.
        check(raises([[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:NULL]), "a flexible space raises an internal inconsistency exception");
        check(raises([[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:NULL]), "and so does a fixed space");

        // A bar button item with a menu.
        UIMenu *menu = [UIMenu menuWithTitle:@"Menu title" children:@[[UICommand commandWithTitle:@"Command" image:nil action:@selector(fire:) propertyList:nil]]];
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.menu" barButtonItem:[[UIBarButtonItem alloc] initWithTitle:@"Menu" menu:menu]];
        check([item isMemberOfClass:[NSMenuToolbarItem class]], "a bar button item with a menu gives a menu toolbar item");
        if ([item isKindOfClass:[NSMenuToolbarItem class]]) {
            NSMenuToolbarItem *menuItem = (NSMenuToolbarItem *)item;
            UIMenu *copy = menuItem.itemMenu;
            check(copy != nil && copy != menu && [copy.title isEqualToString:@"Menu title"] && copy.children.count == 1, "whose menu is a copy of the bar button item's");
            check(menuItem.showsIndicator && [menuItem.label isEqualToString:@"Menu"] && [menuItem.title isEqualToString:@"Menu"] && menuItem.target == nil && menuItem.action == NULL,
                  "and it shows its indicator, with the title as label and title and no action");
        }

        // The menu form representation.
        NSToolbarItem *plain = [[NSToolbarItem alloc] initWithItemIdentifier:@"org.example.plain"];
        check(plain.itemMenuFormRepresentation == nil, "a new item has no menu form representation");
        plain.label = @"Label";
        plain.target = target;
        plain.action = @selector(fire:);
        check(plain.itemMenuFormRepresentation == nil, "and a label and an action do not give it one");
        UICommand *command = [UICommand commandWithTitle:@"Mine" image:nil action:@selector(fire:) propertyList:nil];
        plain.itemMenuFormRepresentation = command;
        UIMenuElement *kept = plain.itemMenuFormRepresentation;
        check(kept != nil && kept != command && [kept isKindOfClass:[UICommand class]] && [kept.title isEqualToString:@"Mine"], "a representation that is set is copied");
        check(plain.itemMenuFormRepresentation == kept, "and the same copy is given each time");
        UIMenu *submenu = [UIMenu menuWithTitle:@"Submenu" children:@[]];
        plain.itemMenuFormRepresentation = submenu;
        check(plain.itemMenuFormRepresentation != submenu && [plain.itemMenuFormRepresentation.title isEqualToString:@"Submenu"], "a menu is copied as well");
        plain.itemMenuFormRepresentation = nil;
        check(plain.itemMenuFormRepresentation == nil, "and nil takes it away");

        // A menu toolbar item's menu.
        NSMenuToolbarItem *menuItem = [[NSMenuToolbarItem alloc] initWithItemIdentifier:@"org.example.menuitem"];
        check([menuItem valueForKey:@"itemMenu"] == nil, "a new menu toolbar item has no menu");
        menuItem.itemMenu = menu;
        UIMenu *held = menuItem.itemMenu;
        check(held != nil && held != menu && [held.title isEqualToString:@"Menu title"] && held.children.count == 1 && menuItem.itemMenu == held,
              "a menu that is set is copied, and the same copy is given each time");

        // The sharing items.
        UIActivityItemsConfiguration *configuration = [[UIActivityItemsConfiguration alloc] initWithObjects:@[@"text"]];
        NSSharingServicePickerToolbarItem *sharing = [[NSSharingServicePickerToolbarItem alloc] initWithItemIdentifier:@"org.example.share"];
        check(sharing.activityItemsConfiguration == nil, "a sharing toolbar item has no configuration");
        sharing.activityItemsConfiguration = configuration;
        check(sharing.activityItemsConfiguration == configuration, "and keeps the one it is given, not a copy");
        NSSharingServicePickerTouchBarItem *touch = [[NSSharingServicePickerTouchBarItem alloc] initWithIdentifier:@"org.example.touch"];
        check(touch.activityItemsConfiguration == nil, "a sharing Touch Bar item has no configuration");
        touch.activityItemsConfiguration = configuration;
        check(touch.activityItemsConfiguration == configuration, "and keeps the one it is given too");

        // The toolbar item that shows a view: UIKit's own class, over AppKit's.
        Class viewItem = NSClassFromString(@"NSUIViewToolbarItem");
        check(viewItem != Nil && class_getSuperclass(viewItem) == [NSToolbarItem class], "NSUIViewToolbarItem is a toolbar item");
        check([viewItem instancesRespondToSelector:@selector(initWithItemIdentifier:uiView:)] && [viewItem instancesRespondToSelector:@selector(uiView)]
              && [viewItem instancesRespondToSelector:@selector(setUIView:)] && ![viewItem instancesRespondToSelector:NSSelectorFromString(@"setUiView:")],
              "it has the initializer, and its view is set with setUIView:");
        objc_property_t viewProperty = class_getProperty(viewItem, "uiView");
        check(viewProperty && strcmp(property_getAttributes(viewProperty), "T@\"UIView\",&,N,SsetUIView:") == 0, "the view is a strong, nonatomic property with that setter");

        // The sidebar separators a toolbar may list.
        NSToolbarItemIdentifier primary = NSToolbarPrimarySidebarTrackingSeparatorItemIdentifier, supplementary = NSToolbarSupplementarySidebarTrackingSeparatorItemIdentifier;
        check([primary isEqualToString:@"NSToolbarPrimarySidebarTrackingSeparatorItem"] && [supplementary isEqualToString:@"NSToolbarSupplementarySidebarTrackingSeparatorItem"],
              "the tracking separators' identifiers are their names without the suffix");

        // A responder provides a Touch Bar.
        UIResponder *responder = [UIResponder new];
        id<NSTouchBarProvider> provider = responder;
        check([UIResponder conformsToProtocol:@protocol(NSTouchBarProvider)] && class_conformsToProtocol([UIResponder class], @protocol(NSTouchBarProvider)) && [UIView conformsToProtocol:@protocol(NSTouchBarProvider)],
              "UIResponder adopts NSTouchBarProvider, itself and not through a superclass");
        check(provider.touchBar == nil, "a responder makes no Touch Bar of its own");
        NSTouchBar *bar = [NSTouchBar new];
        responder.touchBar = bar;
        check(provider.touchBar == bar, "and gives the one it is set");
        responder.touchBar = nil;
        check(provider.touchBar == nil, "until it is taken away");
    }
    if (failures == 0) printf("ok\n");
    return failures == 0 ? 0 : 1;
}
