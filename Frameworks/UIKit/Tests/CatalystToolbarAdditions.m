// What UIKit's additions to AppKit's toolbar and Touch Bar classes do on Mac
// Catalyst: the values the system's UIKit and AppKit gave on Mac Catalyst
// 27.0, in a program with no running application. This repository's UIKit
// does not have the additions yet (see "Missing" in the README), so
// Scripts/test-appkit-catalyst.sh compiles and runs this against the
// system's frameworks only; it is the record the additions are to be written
// from, and is to run against this repository's too once they exist.
//
// The names the system gives its own bar button items follow the user's
// language, so they are compared with each other, never with a spelling.

#import <UIKit/UIKit.h>
#import <AppKit/AppKit.h>
#include <stdio.h>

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
    }
    if (failures == 0) printf("ok\n");
    return failures == 0 ? 0 : 1;
}
