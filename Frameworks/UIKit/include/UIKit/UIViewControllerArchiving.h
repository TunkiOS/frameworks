#import <Foundation/Foundation.h>
#import <UIKit/UIViewController.h>

NS_ASSUME_NONNULL_BEGIN

/// Writing a view controller to an archive, under the keys nibs and
/// storyboards use. A controller is read back by `initWithCoder:`.
@interface UIViewController (UIViewControllerArchiving) <NSCoding>
/// Writes the controller's title, bar items, children, presentation and
/// layout values; a value at its default is left out.
- (void)encodeWithCoder:(NSCoder *)coder;
@end

NS_ASSUME_NONNULL_END
