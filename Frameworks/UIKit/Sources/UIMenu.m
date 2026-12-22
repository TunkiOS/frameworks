#import <UIKit/UIMenu.h>

// The identifiers of the system's menus, with the values the system's UIKit
// gives them.
const UIMenuIdentifier UIMenuApplication = @"com.apple.menu.application";
const UIMenuIdentifier UIMenuFile = @"com.apple.menu.file";
const UIMenuIdentifier UIMenuEdit = @"com.apple.menu.edit";
const UIMenuIdentifier UIMenuView = @"com.apple.menu.view";
const UIMenuIdentifier UIMenuWindow = @"com.apple.menu.window";
const UIMenuIdentifier UIMenuHelp = @"com.apple.menu.help";
const UIMenuIdentifier UIMenuAbout = @"com.apple.menu.about";
const UIMenuIdentifier UIMenuPreferences = @"com.apple.menu.preferences";
const UIMenuIdentifier UIMenuServices = @"com.apple.menu.services";
const UIMenuIdentifier UIMenuHide = @"com.apple.menu.hide";
const UIMenuIdentifier UIMenuQuit = @"com.apple.menu.quit";
const UIMenuIdentifier UIMenuNewItem = @"com.apple.menu.new-item";
const UIMenuIdentifier UIMenuNewScene = @"com.apple.menu.new-item";
const UIMenuIdentifier UIMenuOpen = @"com.apple.menu.open";
const UIMenuIdentifier UIMenuOpenRecent = @"com.apple.menu.open-recent";
const UIMenuIdentifier UIMenuClose = @"com.apple.menu.close";
const UIMenuIdentifier UIMenuPrint = @"com.apple.menu.print";
const UIMenuIdentifier UIMenuDocument = @"com.apple.menu.document";
const UIMenuIdentifier UIMenuUndoRedo = @"com.apple.menu.undo-redo";
const UIMenuIdentifier UIMenuStandardEdit = @"com.apple.menu.standard-edit";
const UIMenuIdentifier UIMenuFind = @"com.apple.menu.find";
const UIMenuIdentifier UIMenuFindPanel = @"com.apple.menu.find-panel";
const UIMenuIdentifier UIMenuReplace = @"com.apple.menu.replace";
const UIMenuIdentifier UIMenuShare = @"com.apple.menu.share";
const UIMenuIdentifier UIMenuTextStyle = @"com.apple.menu.text-style";
const UIMenuIdentifier UIMenuSpelling = @"com.apple.menu.spelling";
const UIMenuIdentifier UIMenuSpellingPanel = @"com.apple.menu.spelling-panel";
const UIMenuIdentifier UIMenuSpellingOptions = @"com.apple.menu.spelling-options";
const UIMenuIdentifier UIMenuSubstitutions = @"com.apple.menu.substitutions";
const UIMenuIdentifier UIMenuSubstitutionsPanel = @"com.apple.menu.substitutions-panel";
const UIMenuIdentifier UIMenuSubstitutionOptions = @"com.apple.menu.substitution-options";
const UIMenuIdentifier UIMenuTransformations = @"com.apple.menu.transformations";
const UIMenuIdentifier UIMenuSpeech = @"com.apple.command.speech";
const UIMenuIdentifier UIMenuLookup = @"com.apple.menu.lookup";
const UIMenuIdentifier UIMenuLearn = @"com.apple.menu.learn";
const UIMenuIdentifier UIMenuFormat = @"com.apple.menu.format";
const UIMenuIdentifier UIMenuAutoFill = @"com.apple.menu.autofill";
const UIMenuIdentifier UIMenuFont = @"com.apple.menu.font";
const UIMenuIdentifier UIMenuTextSize = @"com.apple.menu.text-size";
const UIMenuIdentifier UIMenuTextColor = @"com.apple.menu.text-color";
const UIMenuIdentifier UIMenuTextStylePasteboard = @"com.apple.menu.text-style-pasteboard";
const UIMenuIdentifier UIMenuText = @"com.apple.menu.text";
const UIMenuIdentifier UIMenuWritingDirection = @"com.apple.menu.writing-direction";
const UIMenuIdentifier UIMenuAlignment = @"com.apple.menu.alignment";
const UIMenuIdentifier UIMenuToolbar = @"com.apple.menu.toolbar";
const UIMenuIdentifier UIMenuSidebar = @"com.apple.menu.sidebar";
const UIMenuIdentifier UIMenuFullscreen = @"com.apple.menu.fullscreen";
const UIMenuIdentifier UIMenuMinimizeAndZoom = @"com.apple.menu.minimize-and-zoom";
const UIMenuIdentifier UIMenuBringAllToFront = @"com.apple.menu.bring-all-to-front";
const UIMenuIdentifier UIMenuRoot = @"com.apple.menu.root";

// The factories are unavailable to Swift, so they are written here.
@implementation UIMenu (UIMenuFactories)

+ (UIMenu *)menuWithChildren:(NSArray<UIMenuElement *> *)children {
    return [self menuWithTitle:@"" image:nil identifier:nil options:0 children:children];
}

+ (UIMenu *)menuWithTitle:(NSString *)title children:(NSArray<UIMenuElement *> *)children {
    return [self menuWithTitle:title image:nil identifier:nil options:0 children:children];
}

+ (UIMenu *)menuWithTitle:(NSString *)title image:(UIImage *)image identifier:(UIMenuIdentifier)identifier options:(UIMenuOptions)options children:(NSArray<UIMenuElement *> *)children {
    return [[self alloc] initWithCompatTitle:title image:image identifier:identifier options:options children:children];
}

@end
