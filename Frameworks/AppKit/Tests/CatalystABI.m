// What a Mac Catalyst program sees of AppKit: the whole umbrella header
// compiles for it, and the toolbar and Touch Bar classes, which UIKit's
// Catalyst interface is over, work there. Scripts/test-appkit-catalyst.sh
// compiles this for Mac Catalyst against the SDK's AppKit and against this
// repository's, and runs both: the values are those the system's gave on
// Mac Catalyst 27.0, in a program with no running application.

#import <AppKit/AppKit.h>
#import <objc/runtime.h>
#include <stdio.h>

static int failures = 0;

static void check(BOOL condition, const char *message) {
    if (condition) return;
    fprintf(stderr, "FAIL: %s\n", message);
    failures++;
}

@interface CatalystTarget : NSObject
- (void)fire:(id)sender;
@end

@implementation CatalystTarget
- (void)fire:(id)sender {}
@end

int main(void) {
    @autoreleasepool {
        NSToolbarItemIdentifier identifier = @"org.example.item";
        NSToolbarItem *item = [[NSToolbarItem alloc] initWithItemIdentifier:identifier];
        check([item.itemIdentifier isEqualToString:identifier], "a toolbar item has the identifier it was made with");
        check([item.label isEqualToString:@""] && [item.paletteLabel isEqualToString:@""] && [item.title isEqualToString:@""] && item.toolTip == nil,
              "a new toolbar item has no label, title or help text");
        check(item.isEnabled && !item.isBordered && item.autovalidates && !item.isNavigational && !item.isHidden && item.toolbar == nil,
              "it is enabled, without a border, validated, and in no toolbar");
        check(item.target == nil && item.action == NULL, "it has no target and no action");

        CatalystTarget *target = [CatalystTarget new];
        item.label = @"Label";
        item.title = @"Title";
        item.toolTip = @"Help";
        item.target = target;
        item.action = @selector(fire:);
        item.bordered = YES;
        item.enabled = NO;
        check([item.label isEqualToString:@"Label"] && [item.paletteLabel isEqualToString:@"Label"], "the label is the palette label until that is set");
        check([item.title isEqualToString:@"Title"] && [item.toolTip isEqualToString:@"Help"], "the title and the help text are kept");
        check(item.target == target && item.action == @selector(fire:) && item.isBordered && !item.isEnabled, "and so are the target, the action, the border and the enabled state");

        NSMenuToolbarItem *menuItem = [[NSMenuToolbarItem alloc] initWithItemIdentifier:@"org.example.menu"];
        check([menuItem isKindOfClass:[NSToolbarItem class]] && menuItem.showsIndicator, "a menu toolbar item is a toolbar item, and shows its indicator");

        check([NSToolbarSpaceItemIdentifier isEqualToString:@"NSToolbarSpaceItem"] && [NSToolbarFlexibleSpaceItemIdentifier isEqualToString:@"NSToolbarFlexibleSpaceItem"],
              "the space identifiers have their values");

        NSTouchBar *bar = [NSTouchBar new];
        check(bar.defaultItemIdentifiers.count == 0 && bar.templateItems.count == 0 && bar.delegate == nil, "a new Touch Bar is empty");
        bar.defaultItemIdentifiers = @[NSTouchBarItemIdentifierFlexibleSpace];
        check(bar.defaultItemIdentifiers.count == 1, "and keeps the identifiers it is given");
        check(class_conformsToProtocol([NSTouchBar class], @protocol(NSCoding)), "a Touch Bar can be archived");

        NSSharingServicePickerTouchBarItem *sharing = [[NSSharingServicePickerTouchBarItem alloc] initWithIdentifier:@"org.example.share"];
        check([sharing isKindOfClass:[NSTouchBarItem class]] && [sharing.identifier isEqualToString:@"org.example.share"], "a sharing Touch Bar item has its identifier");
    }
    if (failures == 0) printf("ok\n");
    return failures == 0 ? 0 : 1;
}
