#import <AVKit/AVKit.h>

/// The speeds that a view or a controller lets choose, and the one that was chosen.
__attribute__((visibility("hidden")))
@interface AVKitSpeedChoice : NSObject
@property (nonatomic, copy) NSArray<AVPlaybackSpeed *> *speeds;
@property (nonatomic, readonly) AVPlaybackSpeed *selected;
- (void)select:(AVPlaybackSpeed *)speed player:(AVPlayer *)player;
@end

/// A time as text, such as 1:02:03 or 2:03. Times that aren't numbers are --:--.
__attribute__((visibility("hidden"))) NSString *AVKitTimeText(double seconds);
