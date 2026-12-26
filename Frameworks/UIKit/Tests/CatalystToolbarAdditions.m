// What UIKit's additions to AppKit's toolbar and Touch Bar classes do on Mac
// Catalyst: the values the system's UIKit and AppKit gave on Mac Catalyst
// 27.0, in a program with no running application.
// The same file has to pass with the system's two frameworks, where
// Scripts/test-appkit-catalyst.sh compiles and runs it, and with this
// repository's two, where Scripts/test-uikit-coretext.sh does.
//
// The system's NSUIViewToolbarItem cannot be made without a running
// application, so only its class is looked at here; what this repository's
// does with a view, and that a bar button item's custom view gives one, is
// in ToolbarAdditionsTests.swift.
//
// The names the system gives its own bar button items follow the user's
// language, so they are compared with each other, and with their English
// spelling only where the process runs in English. A system item's symbol is
// compared with the image the symbol's name gives.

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

// Subclasses, with nothing of their own.
@interface ToolbarAdditionsItem : NSToolbarItem
@end
@implementation ToolbarAdditionsItem
@end
@interface ToolbarAdditionsMenuItem : NSMenuToolbarItem
@end
@implementation ToolbarAdditionsMenuItem
@end

// Whether an image is the symbol of a name. The system gives the very image
// the name has for all but one of its items, whose image is drawn the same.
static BOOL isSymbol(UIImage *image, NSString *name) {
    UIImage *symbol = [UIImage systemImageNamed:name];
    if (!image || !symbol) return NO;
    return [image isEqual:symbol] || [UIImagePNGRepresentation(image) isEqual:UIImagePNGRepresentation(symbol)];
}

// Every system item up to the last one named, and one on each side: the
// symbol each is drawn as, "" for one drawn as text, NULL for one that no
// toolbar item is made from; and its name in English.
static const struct { const char *symbol, *name; } systemItems[] = {
    [0] = {NULL, NULL}, // -1
    [1 + UIBarButtonSystemItemDone] = {"checkmark", "Done"},
    [1 + UIBarButtonSystemItemCancel] = {"xmark", "Cancel"},
    [1 + UIBarButtonSystemItemEdit] = {"", "Edit"},
    [1 + UIBarButtonSystemItemSave] = {"", "Save"},
    [1 + UIBarButtonSystemItemAdd] = {"plus", "Add"},
    [1 + UIBarButtonSystemItemFlexibleSpace] = {NULL, NULL},
    [1 + UIBarButtonSystemItemFixedSpace] = {NULL, NULL},
    [1 + UIBarButtonSystemItemCompose] = {"square.and.pencil", "Compose"},
    [1 + UIBarButtonSystemItemReply] = {"arrowshape.turn.up.backward", "Reply"},
    [1 + UIBarButtonSystemItemAction] = {"square.and.arrow.up", "Action"},
    [1 + UIBarButtonSystemItemOrganize] = {"folder", "Organize"},
    [1 + UIBarButtonSystemItemBookmarks] = {"book", "Bookmarks"},
    [1 + UIBarButtonSystemItemSearch] = {"magnifyingglass", "Search"},
    [1 + UIBarButtonSystemItemRefresh] = {"arrow.clockwise", "Refresh"},
    [1 + UIBarButtonSystemItemStop] = {"stop.fill", "Stop"},
    [1 + UIBarButtonSystemItemCamera] = {"camera", "Camera"},
    [1 + UIBarButtonSystemItemTrash] = {"trash", "Trash"},
    [1 + UIBarButtonSystemItemPlay] = {"play.fill", "Play"},
    [1 + UIBarButtonSystemItemPause] = {"pause.fill", "Pause"},
    [1 + UIBarButtonSystemItemRewind] = {"backward.fill", "Rewind"},
    [1 + UIBarButtonSystemItemFastForward] = {"forward.fill", "Fast Forward"},
    [1 + UIBarButtonSystemItemUndo] = {"arrow.uturn.backward", "Undo"},
    [1 + UIBarButtonSystemItemRedo] = {"arrow.uturn.forward", "Redo"},
    [1 + 23] = {NULL, NULL}, // the page curl
    [1 + UIBarButtonSystemItemClose] = {"xmark", "Close"},
    [1 + UIBarButtonSystemItemWritingTools] = {"apple.writing.tools", "Writing Tools"},
    [1 + 26] = {NULL, NULL},
};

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

        // The item is of the class asked, but for a bar button item with a menu.
        UIBarButtonItem *withMenu = [[UIBarButtonItem alloc] initWithTitle:@"Menu" menu:[UIMenu menuWithTitle:@"More" children:@[]]];
        for (Class asked in @[[ToolbarAdditionsItem class], [NSMenuToolbarItem class], [ToolbarAdditionsMenuItem class]]) {
            char message[160];
            item = [asked itemWithItemIdentifier:@"org.example.asked" barButtonItem:titled];
            snprintf(message, sizeof message, "%s makes one of its own class from a bar button item without a menu, not %s", class_getName(asked), object_getClassName(item));
            check([item isMemberOfClass:asked] && [item.itemIdentifier isEqualToString:@"org.example.asked"] && [item.label isEqualToString:@"Hello"], message);
            if ([item isKindOfClass:[NSMenuToolbarItem class]]) check([item valueForKey:@"itemMenu"] == nil && ((NSMenuToolbarItem *)item).showsIndicator, "a menu toolbar item asked for has no menu then, and shows its indicator");
            item = [asked itemWithItemIdentifier:@"org.example.asked" barButtonItem:withMenu];
            snprintf(message, sizeof message, "%s makes a menu toolbar item from one with a menu, not %s", class_getName(asked), object_getClassName(item));
            check([item isMemberOfClass:[NSMenuToolbarItem class]] && [((NSMenuToolbarItem *)item).itemMenu.title isEqualToString:@"More"], message);
        }

        // Every system item: whether an item is made from it, and its name, picture, title and border.
        BOOL english = [NSBundle bundleForClass:[UIBarButtonItem class]].preferredLocalizations.firstObject == nil
            || [[NSBundle bundleForClass:[UIBarButtonItem class]].preferredLocalizations.firstObject hasPrefix:@"en"];
        for (NSInteger index = 0; index < (NSInteger)(sizeof systemItems / sizeof *systemItems); index++) {
            UIBarButtonSystemItem systemItem = (UIBarButtonSystemItem)(index - 1);
            const char *symbol = systemItems[index].symbol;
            char message[160];
            UIBarButtonItem *barButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:systemItem target:nil action:NULL];
            if (!symbol) {
                snprintf(message, sizeof message, "system item %ld raises an internal inconsistency exception", (long)systemItem);
                check(raises(barButtonItem), message);
                continue;
            }
            @try {
                item = [NSToolbarItem itemWithItemIdentifier:@"org.example.system" barButtonItem:barButtonItem];
            } @catch (NSException *exception) {
                snprintf(message, sizeof message, "system item %ld gives a toolbar item", (long)systemItem);
                check(NO, message);
                continue;
            }
            snprintf(message, sizeof message, "system item %ld has a name, which is its label, palette label and help text", (long)systemItem);
            check(item.label.length > 0 && [item.paletteLabel isEqualToString:item.label] && [item.toolTip isEqualToString:item.label], message);
            if (english) {
                snprintf(message, sizeof message, "system item %ld is named %s in English", (long)systemItem, systemItems[index].name);
                check([item.label isEqualToString:@(systemItems[index].name)], message);
            }
            if (*symbol) {
                snprintf(message, sizeof message, "system item %ld is drawn as %s, with no title and a border", (long)systemItem, symbol);
                check(isSymbol(item.image, @(symbol)) && !isSymbol(item.image, @"star") && [item.title isEqualToString:@""] && item.isBordered, message);
            } else {
                snprintf(message, sizeof message, "system item %ld is drawn as text: no image, its name as title, and no border without an action", (long)systemItem);
                check(item.image == nil && [item.title isEqualToString:item.label] && !item.isBordered, message);
            }
        }
        check(!isSymbol([UIImage systemImageNamed:@"xmark"], @"stop.fill"), "two symbols are told apart");

        // A system item keeps its own picture as well as its name.
        UIBarButtonItem *dressed = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemEdit target:nil action:NULL];
        dressed.title = @"Mine";
        dressed.image = star;
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.dressededit" barButtonItem:dressed];
        check(item.image == nil && [item.label isEqualToString:edit] && [item.title isEqualToString:edit] && !item.isBordered, "a system item drawn as text does not take an image it is given");
        dressed = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:nil action:NULL];
        dressed.image = star;
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.dressedadd" barButtonItem:dressed];
        check(isSymbol(item.image, @"plus") && !isSymbol(item.image, @"star") && [item.title isEqualToString:@""], "and one drawn as a symbol keeps its symbol");

        // A menu gives a border, whatever else the item has.
        UIMenu *empty = [UIMenu menuWithTitle:@"More" children:@[]];
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.titlemenu" barButtonItem:[[UIBarButtonItem alloc] initWithTitle:@"More" menu:empty]];
        check([item isMemberOfClass:[NSMenuToolbarItem class]] && item.isBordered && item.image == nil && [item.title isEqualToString:@"More"] && item.action == NULL,
              "a title and a menu give a menu toolbar item with a border, though it has no image and no action");
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.imagemenu" barButtonItem:[[UIBarButtonItem alloc] initWithImage:star menu:empty]];
        check([item isMemberOfClass:[NSMenuToolbarItem class]] && item.isBordered && item.image != nil, "an image and a menu give one with a border too");
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.editmenu" barButtonItem:[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemEdit menu:empty]];
        check([item isMemberOfClass:[NSMenuToolbarItem class]] && item.isBordered && item.image == nil && [item.title isEqualToString:edit], "and so does a system item drawn as text");
        UIBarButtonItem *acting = [[UIBarButtonItem alloc] initWithTitle:@"Both" style:UIBarButtonItemStylePlain target:target action:@selector(fire:)];
        acting.menu = empty;
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.actionmenu" barButtonItem:acting];
        check([item isMemberOfClass:[NSMenuToolbarItem class]] && item.isBordered && item.target == target && item.action == @selector(fire:), "a menu toolbar item takes the target and the action as well");

        // An item with nothing to show: no title, no image, no action and no menu.
        NSArray<UIBarButtonItem *> *nothing = @[[UIBarButtonItem new],
                                                [[UIBarButtonItem alloc] initWithTitle:nil style:UIBarButtonItemStylePlain target:nil action:NULL],
                                                [[UIBarButtonItem alloc] initWithTitle:@"" style:UIBarButtonItemStylePlain target:nil action:NULL]];
        UIImage *blank = nil;
        for (UIBarButtonItem *barButtonItem in nothing) {
            item = [NSToolbarItem itemWithItemIdentifier:@"org.example.nothing" barButtonItem:barButtonItem];
            check([item isMemberOfClass:[NSToolbarItem class]] && [item.label isEqualToString:@""] && [item.title isEqualToString:@""] && [item.toolTip isEqualToString:@""],
                  "an item with no title has an empty label, title and help text");
            check(item.image != nil && CGSizeEqualToSize(item.image.size, CGSizeMake(1, 1)) && item.isBordered, "with nothing else to show it has a picture of one point, and a border");
            check(blank == nil || item.image == blank, "the same picture each time");
            blank = item.image;
        }
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.emptyaction" barButtonItem:[[UIBarButtonItem alloc] initWithTitle:@"" style:UIBarButtonItemStylePlain target:target action:@selector(fire:)]];
        check(item.image == nil && item.isBordered && item.action == @selector(fire:), "an empty title with an action has the border and no picture");
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.emptymenu" barButtonItem:[[UIBarButtonItem alloc] initWithTitle:@"" menu:empty]];
        check(item.image == nil && item.isBordered, "and so has an empty title with a menu");
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.blanktitle" barButtonItem:[[UIBarButtonItem alloc] initWithTitle:@" " style:UIBarButtonItemStylePlain target:nil action:NULL]];
        check(item.image == nil && !item.isBordered && [item.title isEqualToString:@" "], "a title of one space is a title");
        UIBarButtonItem *none = nil;
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.none" barButtonItem:none];
        check([item isMemberOfClass:[NSToolbarItem class]] && [item.label isEqualToString:@""] && item.image != nil && CGSizeEqualToSize(item.image.size, CGSizeMake(1, 1)) && item.isBordered,
              "no bar button item at all gives the item with nothing to show");
        check(item.toolTip == nil, "whose help text is nil, not empty");

        // A primary action is not the item's action.
        UIAction *primaryAction = [UIAction actionWithTitle:@"Primary" image:nil identifier:nil handler:^(UIAction *action) {}];
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.primary" barButtonItem:[[UIBarButtonItem alloc] initWithPrimaryAction:primaryAction]];
        check([item.label isEqualToString:@"Primary"] && [item.title isEqualToString:@"Primary"] && item.image == nil, "a primary action's title is the item's label and title");
        check(item.target == nil && item.action == NULL && !item.isBordered, "and it gives no target, no action and no border");
        primaryAction = [UIAction actionWithTitle:@"Primary" image:star identifier:nil handler:^(UIAction *action) {}];
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.primaryimage" barButtonItem:[[UIBarButtonItem alloc] initWithPrimaryAction:primaryAction]];
        check([item.label isEqualToString:@"Primary"] && [item.title isEqualToString:@""] && item.image != nil && item.isBordered, "a primary action's image is the item's, with the title as label only");
        item = [NSToolbarItem itemWithItemIdentifier:@"org.example.primaryadd" barButtonItem:[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd primaryAction:primaryAction]];
        check(isSymbol(item.image, @"plus") && ![item.label isEqualToString:@"Primary"] && item.action == NULL, "a system item with a primary action is the system item");

        // Being disabled is not taken.
        UIBarButtonItem *disabled = [[UIBarButtonItem alloc] initWithTitle:@"Off" style:UIBarButtonItemStyleDone target:target action:@selector(fire:)];
        disabled.enabled = NO;
        check([NSToolbarItem itemWithItemIdentifier:@"org.example.disabled" barButtonItem:disabled].isEnabled, "a disabled bar button item gives an enabled toolbar item");

        // Spaces are not items.
        check(raises([[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:NULL]), "a flexible space raises an internal inconsistency exception");
        check(raises([[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:NULL]), "and so does a fixed space");
        check(raises([UIBarButtonItem fixedSpaceItemOfWidth:10]) && raises([UIBarButtonItem flexibleSpaceItem]), "and the spaces made by name raise too");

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

        // What UIKit adds is not copied with the item.
        plain.itemMenuFormRepresentation = submenu;
        check([[plain copy] itemMenuFormRepresentation] == nil, "a copy of a toolbar item has no menu form representation");
        NSMenuToolbarItem *menuCopy = [menuItem copy];
        check([menuCopy isMemberOfClass:[NSMenuToolbarItem class]] && [menuCopy respondsToSelector:@selector(itemMenu)] && [menuCopy valueForKey:@"itemMenu"] == nil,
              "a copy of a menu toolbar item is a menu toolbar item with no menu");
        NSSharingServicePickerToolbarItem *sharingCopy = [sharing copy];
        check([sharingCopy isMemberOfClass:[NSSharingServicePickerToolbarItem class]] && [sharingCopy respondsToSelector:@selector(activityItemsConfiguration)] && sharingCopy.activityItemsConfiguration == nil,
              "and a copy of a sharing toolbar item is one with no configuration");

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
