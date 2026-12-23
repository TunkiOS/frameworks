#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIView;
@class UIViewController;

/// The key under which a restored controller's storyboard is kept in the coder.
extern NSString *const UIStateRestorationViewControllerStoryboardKey NS_SWIFT_NAME(UIApplication.stateRestorationViewControllerStoryboardKey) API_AVAILABLE(ios(6.0), macCatalyst(13.1)) API_UNAVAILABLE(watchos);
/// The key under which the app's bundle version is kept when its state is saved.
extern NSString *const UIApplicationStateRestorationBundleVersionKey NS_SWIFT_NAME(UIApplication.stateRestorationBundleVersionKey) API_AVAILABLE(ios(6.0), macCatalyst(13.1)) API_UNAVAILABLE(watchos);
/// The key under which the device's interface idiom is kept when the app's state is saved.
extern NSString *const UIApplicationStateRestorationUserInterfaceIdiomKey NS_SWIFT_NAME(UIApplication.stateRestorationUserInterfaceIdiomKey) API_AVAILABLE(ios(6.0), macCatalyst(13.1)) API_UNAVAILABLE(watchos);
/// The key under which the time the app's state was saved is kept.
extern NSString *const UIApplicationStateRestorationTimestampKey NS_SWIFT_NAME(UIApplication.stateRestorationTimestampKey) API_AVAILABLE(ios(7.0), macCatalyst(13.1)) API_UNAVAILABLE(watchos);
/// The key under which the system's version is kept when the app's state is saved.
extern NSString *const UIApplicationStateRestorationSystemVersionKey NS_SWIFT_NAME(UIApplication.stateRestorationSystemVersionKey) API_AVAILABLE(ios(7.0), macCatalyst(13.1)) API_UNAVAILABLE(watchos);

/// A class that makes a view controller again when the app's state is restored.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIViewControllerRestoration
/// The controller for the identifiers' path, or nil to leave it out of the restored state.
+ (nullable UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray<NSString *> *)identifierComponents coder:(NSCoder *)coder;
@end

/// A data source that names its items by identifiers that last across launches, so that saved
/// selections and positions find the same items again.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIDataSourceModelAssociation
/// The lasting identifier of the item at the index path in the view.
- (nullable NSString *)modelIdentifierForElementAtIndexPath:(NSIndexPath *)idx inView:(UIView *)view;
/// The index path in the view of the item with the lasting identifier.
- (nullable NSIndexPath *)indexPathForElementWithModelIdentifier:(NSString *)identifier inView:(UIView *)view;
@end

@protocol UIObjectRestoration;

/// An object whose state is saved and restored with the app's.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIStateRestoring <NSObject>
@optional
/// The object whose saved state this object's is kept under.
@property (nonatomic, readonly, nullable) id<UIStateRestoring> restorationParent;
/// The class that finds or makes the object again when its state is restored.
@property (nonatomic, readonly, nullable) Class<UIObjectRestoration> objectRestorationClass;
/// Saves the object's state into the coder.
- (void)encodeRestorableStateWithCoder:(NSCoder *)coder;
/// Reads the object's state back from the coder.
- (void)decodeRestorableStateWithCoder:(NSCoder *)coder;
/// Called once every object's state has been restored.
- (void)applicationFinishedRestoringState;
@end

/// A class that finds or makes an object again when the app's state is restored.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIObjectRestoration
/// The object for the identifiers' path, or nil to leave it out of the restored state.
+ (nullable id<UIStateRestoring>)objectWithRestorationIdentifierPath:(NSArray<NSString *> *)identifierComponents coder:(NSCoder *)coder;
@end

NS_ASSUME_NONNULL_END
