#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <MediaPlayer/MediaPlayerDefines.h>

#if !TARGET_OS_OSX
#import <UIKit/UIViewController.h>

@class MPMoviePlayerController;

/// A view controller that plays a movie over the whole screen.
API_DEPRECATED("Use AVFoundation.", ios(3.2, 9.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface MPMoviePlayerViewController : UIViewController
/// A view controller for the movie at a URL.
- (instancetype)initWithContentURL:(NSURL *)contentURL __attribute__((objc_designated_initializer));
/// The player of the movie.
@property (nonatomic, readonly) MPMoviePlayerController *moviePlayer;
@end

/// Showing a movie over another view controller.
@interface UIViewController (MPMoviePlayerViewController)
/// Presents the movie, which begins to play.
- (void)presentMoviePlayerViewControllerAnimated:(MPMoviePlayerViewController *)moviePlayerViewController API_DEPRECATED("Use AVFoundation.", ios(3.2, 9.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// Dismisses the movie that this view controller presents.
- (void)dismissMoviePlayerViewControllerAnimated API_DEPRECATED("Use AVFoundation.", ios(3.2, 9.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end
#endif
