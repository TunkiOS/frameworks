#import <AVKit/AVPictureInPictureController.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// What a video call shows in picture in picture.
API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface AVPictureInPictureVideoCallViewController : UIViewController
@end

/// Video calls.
@interface AVPictureInPictureControllerContentSource (VideoCallSupport)
/// Makes a source from the view a call is in, and what stands for it in picture in picture.
- (instancetype)initWithActiveVideoCallSourceView:(UIView *)sourceView contentViewController:(AVPictureInPictureVideoCallViewController *)contentViewController API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// The view the call is in.
@property (nonatomic, weak, readonly) UIView *activeVideoCallSourceView API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// What stands for the call in picture in picture.
@property (nonatomic, readonly) AVPictureInPictureVideoCallViewController *activeVideoCallContentViewController API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

NS_ASSUME_NONNULL_END
