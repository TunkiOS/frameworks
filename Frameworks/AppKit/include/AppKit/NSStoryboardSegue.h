#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The identifier a storyboard gives a segue.
typedef NSString * NSStoryboardSegueIdentifier NS_SWIFT_BRIDGED_TYPEDEF NS_SWIFT_NAME(NSStoryboardSegue.Identifier);

/// A transition from one controller to another that a storyboard describes.
NS_SWIFT_UI_ACTOR
@interface NSStoryboardSegue : NSObject

/// Makes a segue that runs the handler when it is performed.
+ (instancetype)segueWithIdentifier:(NSStoryboardSegueIdentifier)identifier source:(id)sourceController destination:(id)destinationController performHandler:(void (^)(void))performHandler NS_SWIFT_NAME(segue(identifier:source:destination:performHandler:));
/// Makes a segue between the two controllers.
- (instancetype)initWithIdentifier:(NSStoryboardSegueIdentifier)identifier source:(id)sourceController destination:(id)destinationController NS_DESIGNATED_INITIALIZER;

/// The segue's identifier.
@property (nullable, readonly, copy) NSStoryboardSegueIdentifier identifier;
/// The controller the segue starts from.
@property (readonly, strong) id sourceController;
/// The controller the segue leads to.
@property (readonly, strong) id destinationController;

/// Carries the segue out: runs its handler, or shows the destination.
- (void)perform;

@end

/// What a controller that takes part in segues answers.
@protocol NSSeguePerforming <NSObject>
@optional
/// Told before a segue from this controller is performed.
- (void)prepareForSegue:(NSStoryboardSegue *)segue sender:(nullable id)sender NS_SWIFT_UI_ACTOR;
/// Performs the segue of the identifier from this controller.
- (void)performSegueWithIdentifier:(NSStoryboardSegueIdentifier)identifier sender:(nullable id)sender NS_SWIFT_UI_ACTOR;
/// Whether the segue of the identifier should be performed.
- (BOOL)shouldPerformSegueWithIdentifier:(NSStoryboardSegueIdentifier)identifier sender:(nullable id)sender NS_SWIFT_UI_ACTOR;
@end

NS_ASSUME_NONNULL_END
