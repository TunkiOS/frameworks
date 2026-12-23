#import <Foundation/Foundation.h>
#import <UIKit/UITraitCollection.h>
#import <UIKit/UIView.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UIScene.h>
#import <UIKit/UIPresentationController.h>

NS_ASSUME_NONNULL_BEGIN

/// A view's traits: those of what holds it (its controller, its superview,
/// its window's scene or the screen) with its own overrides laid over them.
@interface UIView (UITraitEnvironment) <UITraitEnvironment, UITraitChangeObservable>
/// The traits as last brought up to date.
@property (nonatomic, readonly) UITraitCollection *traitCollection API_AVAILABLE(ios(8.0));
/// The values the view sets for itself and its subviews.
@property (nonatomic, readonly) id<UITraitOverrides> traitOverrides NS_SWIFT_NAME(__traitOverrides) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// The interface style the view sets, or unspecified to take its container's.
@property (nonatomic) UIUserInterfaceStyle overrideUserInterfaceStyle API_AVAILABLE(tvos(13.0), ios(13.0)) API_UNAVAILABLE(watchos);
/// Brings the traits of the view and what it contains up to date now, if a
/// change is waiting, and tells whoever registered of the changes.
- (void)updateTraitsIfNeeded API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Called after the traits changed; a plain view does nothing.
- (void)traitCollectionDidChange:(nullable UITraitCollection *)previousTraitCollection API_DEPRECATED("Use the trait change registration APIs declared in the UITraitChangeObservable protocol", ios(8.0, 17.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Calls a block after any of the traits changes, with the object and its traits before.
- (id<UITraitChangeRegistration>)registerForTraitChanges:(NSArray<UITrait> *)traits withHandler:(UITraitChangeHandler)handler NS_SWIFT_NAME(__registerForTraitChanges(_:withHandler:)) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Sends an action to a target after any of the traits changes.
- (id<UITraitChangeRegistration>)registerForTraitChanges:(NSArray<UITrait> *)traits withTarget:(id)target action:(SEL)action NS_SWIFT_NAME(__registerForTraitChanges(_:withTarget:action:)) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Sends an action to the object itself after any of the traits changes.
- (id<UITraitChangeRegistration>)registerForTraitChanges:(NSArray<UITrait> *)traits withAction:(SEL)action NS_SWIFT_NAME(__registerForTraitChanges(_:withAction:)) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Ends a registration.
- (void)unregisterForTraitChanges:(id<UITraitChangeRegistration>)registration NS_SWIFT_NAME(__unregisterForTraitChanges(_:)) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

/// A controller's traits: those of its parent (with the parent's override
/// for it), its presentation, or where its view is, with its own overrides
/// laid over them.
@interface UIViewController (UITraitEnvironment) <UITraitEnvironment, UITraitChangeObservable>
/// The traits as last brought up to date.
@property (nonatomic, readonly) UITraitCollection *traitCollection API_AVAILABLE(ios(8.0));
/// The values the controller sets for itself and what it contains.
@property (nonatomic, readonly) id<UITraitOverrides> traitOverrides NS_SWIFT_NAME(__traitOverrides) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// The interface style the controller sets, or unspecified to take its container's.
@property (nonatomic) UIUserInterfaceStyle overrideUserInterfaceStyle API_AVAILABLE(tvos(13.0), ios(13.0)) API_UNAVAILABLE(watchos);
/// Brings the traits of the controller and what it contains up to date now.
- (void)updateTraitsIfNeeded API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Called after the traits changed; a plain controller does nothing.
- (void)traitCollectionDidChange:(nullable UITraitCollection *)previousTraitCollection API_DEPRECATED("Use the trait change registration APIs declared in the UITraitChangeObservable protocol", ios(8.0, 17.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Sets traits laid over a child's, or nil for none.
- (void)setOverrideTraitCollection:(nullable UITraitCollection *)collection forChildViewController:(UIViewController *)childViewController NS_SWIFT_NAME(setOverrideTraitCollection(_:forChild:)) API_DEPRECATED("Use the traitOverrides property on the child view controller instead", ios(8.0, 17.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// The traits set for a child, if any.
- (nullable UITraitCollection *)overrideTraitCollectionForChildViewController:(UIViewController *)childViewController NS_SWIFT_NAME(overrideTraitCollection(forChild:)) API_DEPRECATED("Use the traitOverrides property on the child view controller instead", ios(8.0, 17.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Calls a block after any of the traits changes, with the object and its traits before.
- (id<UITraitChangeRegistration>)registerForTraitChanges:(NSArray<UITrait> *)traits withHandler:(UITraitChangeHandler)handler NS_SWIFT_NAME(__registerForTraitChanges(_:withHandler:)) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Sends an action to a target after any of the traits changes.
- (id<UITraitChangeRegistration>)registerForTraitChanges:(NSArray<UITrait> *)traits withTarget:(id)target action:(SEL)action NS_SWIFT_NAME(__registerForTraitChanges(_:withTarget:action:)) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Sends an action to the object itself after any of the traits changes.
- (id<UITraitChangeRegistration>)registerForTraitChanges:(NSArray<UITrait> *)traits withAction:(SEL)action NS_SWIFT_NAME(__registerForTraitChanges(_:withAction:)) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Ends a registration.
- (void)unregisterForTraitChanges:(id<UITraitChangeRegistration>)registration NS_SWIFT_NAME(__unregisterForTraitChanges(_:)) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

/// A presentation's traits: the presenting controller's, with the
/// presentation's overrides laid over them.
@interface UIPresentationController (UITraitEnvironment) <UITraitEnvironment, UITraitChangeObservable>
/// The traits as last brought up to date.
@property (nonatomic, readonly) UITraitCollection *traitCollection API_AVAILABLE(ios(8.0));
/// The values the presentation sets for the presented controller.
@property (nonatomic, readonly) id<UITraitOverrides> traitOverrides NS_SWIFT_NAME(__traitOverrides) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Called after the traits changed; a plain presentation does nothing.
- (void)traitCollectionDidChange:(nullable UITraitCollection *)previousTraitCollection API_DEPRECATED("Use the trait change registration APIs declared in the UITraitChangeObservable protocol", ios(8.0, 17.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Calls a block after any of the traits changes, with the object and its traits before.
- (id<UITraitChangeRegistration>)registerForTraitChanges:(NSArray<UITrait> *)traits withHandler:(UITraitChangeHandler)handler NS_SWIFT_NAME(__registerForTraitChanges(_:withHandler:)) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Sends an action to a target after any of the traits changes.
- (id<UITraitChangeRegistration>)registerForTraitChanges:(NSArray<UITrait> *)traits withTarget:(id)target action:(SEL)action NS_SWIFT_NAME(__registerForTraitChanges(_:withTarget:action:)) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Sends an action to the object itself after any of the traits changes.
- (id<UITraitChangeRegistration>)registerForTraitChanges:(NSArray<UITrait> *)traits withAction:(SEL)action NS_SWIFT_NAME(__registerForTraitChanges(_:withAction:)) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Ends a registration.
- (void)unregisterForTraitChanges:(id<UITraitChangeRegistration>)registration NS_SWIFT_NAME(__unregisterForTraitChanges(_:)) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

/// A window scene's trait overrides and registrations.
@interface UIWindowScene (UITraitEnvironment) <UITraitChangeObservable>
/// The values the scene sets for its windows.
@property (nonatomic, readonly) id<UITraitOverrides> traitOverrides NS_SWIFT_NAME(__traitOverrides) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Calls a block after any of the traits changes, with the object and its traits before.
- (id<UITraitChangeRegistration>)registerForTraitChanges:(NSArray<UITrait> *)traits withHandler:(UITraitChangeHandler)handler NS_SWIFT_NAME(__registerForTraitChanges(_:withHandler:)) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Sends an action to a target after any of the traits changes.
- (id<UITraitChangeRegistration>)registerForTraitChanges:(NSArray<UITrait> *)traits withTarget:(id)target action:(SEL)action NS_SWIFT_NAME(__registerForTraitChanges(_:withTarget:action:)) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Sends an action to the object itself after any of the traits changes.
- (id<UITraitChangeRegistration>)registerForTraitChanges:(NSArray<UITrait> *)traits withAction:(SEL)action NS_SWIFT_NAME(__registerForTraitChanges(_:withAction:)) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Ends a registration.
- (void)unregisterForTraitChanges:(id<UITraitChangeRegistration>)registration NS_SWIFT_NAME(__unregisterForTraitChanges(_:)) API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
