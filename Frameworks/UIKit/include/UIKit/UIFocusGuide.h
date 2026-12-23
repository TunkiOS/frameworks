#import <Foundation/Foundation.h>
#import <UIKit/NSLayoutAnchor.h>
#import <UIKit/UIFocus.h>

NS_ASSUME_NONNULL_BEGIN

/// A layout guide that focus can move onto, and that sends focus on to the
/// environments it names.
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIFocusGuide : UILayoutGuide
/// Whether the guide takes part in focus; YES at first.
@property (nonatomic, getter=isEnabled) BOOL enabled;
/// Where focus goes when it reaches the guide; empty at first, and setting
/// nil empties it.
@property (nonatomic, copy, null_resettable) NSArray<id<UIFocusEnvironment>> *preferredFocusEnvironments API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// The one view focus goes to; setting it replaces the preferred environments.
@property (nonatomic, weak, nullable) UIView *preferredFocusedView API_DEPRECATED_WITH_REPLACEMENT("preferredFocusEnvironments", ios(9.0, 10.0)) API_UNAVAILABLE(visionos, watchos);
@end

NS_ASSUME_NONNULL_END
