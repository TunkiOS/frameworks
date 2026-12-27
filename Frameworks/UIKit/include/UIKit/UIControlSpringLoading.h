#import <Foundation/Foundation.h>
#import <UIKit/UIButton.h>
#import <UIKit/UISegmentedControl.h>
#import <UIKit/UISpringLoadedInteraction.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIButton (UISpringLoading) <UISpringLoadedInteractionSupporting>
/// Whether a drag held over the button presses it.
@property (nonatomic, assign, getter=isSpringLoaded) BOOL springLoaded API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
@end

@interface UISegmentedControl (UISpringLoading) <UISpringLoadedInteractionSupporting>
/// Whether a drag held over a segment selects it.
@property (nonatomic, assign, getter=isSpringLoaded) BOOL springLoaded API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
@end

NS_ASSUME_NONNULL_END
