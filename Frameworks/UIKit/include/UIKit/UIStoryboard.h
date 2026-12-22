#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIViewController;

/// Makes a storyboard's controller from its archive, or returns nil to
/// have the storyboard make it.
typedef __kindof UIViewController *_Nullable (^UIStoryboardViewControllerCreator)(NSCoder *coder);

/// A compiled storyboard: view controllers by identifier, each in its own nib.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(5.0), macCatalyst(13.1))
@interface UIStoryboard : NSObject

/// The storyboard of a name in a bundle, or in the main bundle. Raises
/// if there is none.
+ (UIStoryboard *)storyboardWithName:(NSString *)name bundle:(nullable NSBundle *)storyboardBundleOrNil NS_SWIFT_NAME(storyboard(name:bundle:)) API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// A new instance of the storyboard's initial controller; nil if it has none.
- (nullable __kindof UIViewController *)instantiateInitialViewController API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// The same, made by a block given the controller's archive. The block is
/// not marked NS_NOESCAPE, which Swift cannot implement for an optional
/// block; callers see no difference.
- (nullable __kindof UIViewController *)instantiateInitialViewControllerWithCreator:(nullable UIStoryboardViewControllerCreator)block API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A new instance of the controller with an identifier. Raises if there is none.
- (__kindof UIViewController *)instantiateViewControllerWithIdentifier:(NSString *)identifier API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// The same, made by a block given the controller's archive.
- (__kindof UIViewController *)instantiateViewControllerWithIdentifier:(NSString *)identifier creator:(nullable UIStoryboardViewControllerCreator)block API_AVAILABLE(ios(13.0), macCatalyst(13.1));

@end

NS_ASSUME_NONNULL_END
