#import <Foundation/Foundation.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UIStoryboard.h>

NS_ASSUME_NONNULL_BEGIN

/// A transition from one view controller to another.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(5.0), macCatalyst(13.1))
@interface UIStoryboardSegue : NSObject

/// A segue that runs a block when performed.
+ (instancetype)segueWithIdentifier:(nullable NSString *)identifier source:(UIViewController *)source destination:(UIViewController *)destination performHandler:(void (^)(void))performHandler NS_SWIFT_NAME(segue(identifier:source:destination:performHandler:)) API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// A segue between two controllers; a subclass says how it is performed.
- (instancetype)initWithIdentifier:(nullable NSString *)identifier source:(UIViewController *)source destination:(UIViewController *)destination NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(5.0), macCatalyst(13.1));
- (instancetype)init NS_UNAVAILABLE;

/// The segue's name.
@property (nullable, nonatomic, copy, readonly) NSString *identifier API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// The controller the segue starts from.
@property (nonatomic, readonly) __kindof UIViewController *sourceViewController NS_SWIFT_NAME(source) API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// The controller the segue leads to.
@property (nonatomic, readonly) __kindof UIViewController *destinationViewController NS_SWIFT_NAME(destination) API_AVAILABLE(ios(5.0), macCatalyst(13.1));

/// Runs the transition: the handler, or a subclass's own. Raises for a
/// segue with neither.
- (void)perform API_AVAILABLE(ios(5.0), macCatalyst(13.1));

@end

/// Where an unwind segue started.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(9.0), macCatalyst(13.1))
@interface UIStoryboardUnwindSegueSource : NSObject

- (instancetype)init NS_UNAVAILABLE;

/// The controller the unwind starts from.
@property (readonly) UIViewController *sourceViewController API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// The action that chooses the destination.
@property (readonly) SEL unwindAction API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// What started the unwind.
@property (readonly, nullable) id sender API_AVAILABLE(ios(9.0), macCatalyst(13.1));

@end

@interface UIViewController (UIStoryboardSegues)

/// The storyboard the controller came from, if any.
@property (nullable, nonatomic, readonly, strong) UIStoryboard *storyboard API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Performs the controller's storyboard segue of an identifier, after
/// -prepareForSegue:sender:. Raises if it has none.
- (void)performSegueWithIdentifier:(NSString *)identifier sender:(nullable id)sender API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Whether a segue started by a control may go ahead; yes unless overridden.
- (BOOL)shouldPerformSegueWithIdentifier:(NSString *)identifier sender:(nullable id)sender API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// Sent before a segue from the controller is performed; does nothing
/// unless overridden.
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(nullable id)sender API_AVAILABLE(ios(5.0), macCatalyst(13.1));

@end

NS_ASSUME_NONNULL_END
