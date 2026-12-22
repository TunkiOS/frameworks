#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <objc/runtime.h>

// Menu and menu item calls from the first releases, deprecated before Swift
// could call them. A menu keeps the drawing objects it is given and tells
// each its menu; menus are never shown attached here. Titles have no
// mnemonics: setting a title with one takes the ampersands out.

static const void *NSMenuRepresentationKey = &NSMenuRepresentationKey;
static const void *NSMenuContextRepresentationKey = &NSMenuContextRepresentationKey;
static const void *NSMenuTearOffRepresentationKey = &NSMenuTearOffRepresentationKey;

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

/// Keeps the object under the key and, when it answers setMenu:, tells it the menu.
static void NSMenuKeepRepresentation(NSMenu *menu, const void *key, id representation) {
    objc_setAssociatedObject(menu, key, representation, OBJC_ASSOCIATION_RETAIN);
    if ([representation respondsToSelector:@selector(setMenu:)]) {
        [representation setMenu:menu];
    }
}

@implementation NSMenu (NSMenuLegacy)

- (void)setMenuRepresentation:(id)menuRep {
    NSMenuKeepRepresentation(self, NSMenuRepresentationKey, menuRep);
}

- (id)menuRepresentation {
    return objc_getAssociatedObject(self, NSMenuRepresentationKey);
}

- (void)setContextMenuRepresentation:(id)menuRep {
    NSMenuKeepRepresentation(self, NSMenuContextRepresentationKey, menuRep);
}

- (id)contextMenuRepresentation {
    return objc_getAssociatedObject(self, NSMenuContextRepresentationKey);
}

- (void)setTearOffMenuRepresentation:(id)menuRep {
    NSMenuKeepRepresentation(self, NSMenuTearOffRepresentationKey, menuRep);
}

- (id)tearOffMenuRepresentation {
    return objc_getAssociatedObject(self, NSMenuTearOffRepresentationKey);
}

+ (void)setMenuZone:(NSZone *)zone {
}

- (NSMenu *)attachedMenu {
    return nil;
}

- (BOOL)isAttached {
    return NO;
}

- (NSPoint)locationForSubmenu:(NSMenu *)submenu {
    return NSZeroPoint;
}

@end

// QUIRK: an item has no mnemonic, whatever its title was set with: the
// location stays NSNotFound and the mnemonic empty; observed on macOS 27.0.1
// through NSMenuItem, pinned by ListControlTests.
@implementation NSMenuItem (NSMenuItemLegacy)

- (void)setMnemonicLocation:(NSUInteger)location {
}

- (NSUInteger)mnemonicLocation {
    return NSNotFound;
}

- (NSString *)mnemonic {
    return @"";
}

@end

#pragma clang diagnostic pop
#endif
