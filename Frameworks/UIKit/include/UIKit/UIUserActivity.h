#import <Foundation/Foundation.h>
#import <UIKit/UIResponder.h>

NS_ASSUME_NONNULL_BEGIN

/// An object that can take up the state a user activity carries.
API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIUserActivityRestoring <NSObject>
/// Restores the state the activity carries.
- (void)restoreUserActivityState:(NSUserActivity *)userActivity;
@end

/// The user activity a responder takes part in.
@interface UIResponder (UIResponderUserActivity) <UIUserActivityRestoring>
/// The activity the responder keeps up to date; nil at first.
@property (nullable, nonatomic, strong) NSUserActivity *userActivity API_AVAILABLE(ios(8.0));
/// Adds the responder's state to the activity before it is saved; does nothing unless overridden.
- (void)updateUserActivityState:(NSUserActivity *)activity API_AVAILABLE(ios(8.0));
/// Takes up the activity's state; does nothing unless overridden.
- (void)restoreUserActivityState:(NSUserActivity *)activity API_AVAILABLE(ios(8.0));
@end

/// The identifier UIKit's scenes match activities by. Foundation's user
/// activity already has it on every Darwin system, so this category is only
/// declared, and nothing here replaces Foundation's methods.
@interface NSUserActivity (UISceneActivationConditions)
/// The identifier that picks which scene the activity opens in.
@property (nullable, copy, nonatomic) NSString *targetContentIdentifier API_AVAILABLE(ios(13.0));
@end

/// A user activity can travel through an item provider, as drag and drop
/// does, under the type `com.apple.uikit.useractivity`.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos)
@interface NSUserActivity (NSItemProvider) <NSItemProviderReading, NSItemProviderWriting>
@end

NS_ASSUME_NONNULL_END
