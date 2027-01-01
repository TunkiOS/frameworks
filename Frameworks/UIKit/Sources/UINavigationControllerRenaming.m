#import <UIKit/UIKit.h>

// What UINavigationController's Swift implementation does for the method below.
@interface UINavigationController (TitleRenaming)
- (void)_compatRenameTitle;
@end

// Written here: a Swift override of rename: would add a symbol to what UIKit exports.
@implementation UINavigationController (Renaming)

- (void)rename:(id)sender {
    [self _compatRenameTitle];
}

@end
