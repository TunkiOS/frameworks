#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The name of a storyboard in a bundle, without its extension.
typedef NSString * NSStoryboardName NS_SWIFT_BRIDGED_TYPEDEF NS_SWIFT_NAME(NSStoryboard.Name);
/// The identifier a storyboard gives a controller.
typedef NSString * NSStoryboardSceneIdentifier NS_SWIFT_BRIDGED_TYPEDEF NS_SWIFT_NAME(NSStoryboard.SceneIdentifier);
/// Makes a controller from the archive it is decoded from, or returns nil for the usual -initWithCoder:.
typedef id _Nullable (^NSStoryboardControllerCreator)(NSCoder *coder) NS_SWIFT_NAME(NSStoryboard.ControllerCreator);

/// A compiled storyboard: a directory of nibs, one for each scene, and a
/// list naming the initial controller and the nib of each identifier.
NS_SWIFT_UI_ACTOR
@interface NSStoryboard : NSObject

/// The storyboard the application's main window came from, if it has one.
@property (class, readonly, strong, nullable) NSStoryboard *mainStoryboard NS_SWIFT_NAME(main);

/// The storyboard of that name in the bundle (the main bundle's if nil).
+ (instancetype)storyboardWithName:(NSStoryboardName)name bundle:(nullable NSBundle *)storyboardBundleOrNil NS_SWIFT_NAME(storyboard(name:bundle:));

/// Makes the storyboard's initial controller, or nil if it names none.
- (nullable id)instantiateInitialController;
/// Makes the initial controller, letting the block make it from its archive.
- (nullable id)instantiateInitialControllerWithCreator:(nullable NSStoryboardControllerCreator)block;
/// Makes the controller of the identifier.
- (id)instantiateControllerWithIdentifier:(NSStoryboardSceneIdentifier)identifier;
/// Makes the controller of the identifier, letting the block make it from its archive.
- (id)instantiateControllerWithIdentifier:(NSStoryboardSceneIdentifier)identifier creator:(nullable NSStoryboardControllerCreator)block;

@end

NS_ASSUME_NONNULL_END
