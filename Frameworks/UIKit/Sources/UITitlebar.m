// A Mac window's title bar. It is written in Objective-C because its
// toolbar is AppKit's NSToolbar, which UIKit's Swift cannot name: the
// title bar keeps the toolbar and its other settings for the code that
// draws the window.

#import <UIKit/UIKit.h>

@implementation UITitlebar
@synthesize titleVisibility = _titleVisibility;
@synthesize toolbarStyle = _toolbarStyle;
@synthesize separatorStyle = _separatorStyle;
@synthesize toolbar = _toolbar;
@synthesize autoHidesToolbarInFullScreen = _autoHidesToolbarInFullScreen;
@synthesize representedURL = _representedURL;
@end
