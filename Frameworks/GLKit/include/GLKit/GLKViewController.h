#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GLKit/GLKView.h>
#import <UIKit/UIKit.h>

@protocol GLKViewControllerDelegate;

NS_ASSUME_NONNULL_BEGIN

/// Draws a `GLKView` again and again while it is on the screen.
OPENGLES_DEPRECATED(ios(5.0, 12.0), tvos(9.0, 12.0))
API_UNAVAILABLE(macos)
@interface GLKViewController : UIViewController <NSCoding, GLKViewDelegate>
/// Who prepares each frame.
@property (nullable, nonatomic, assign) IBOutlet id<GLKViewControllerDelegate> delegate;
/// How many frames a second there should be. It is 30 at first.
@property (nonatomic) NSInteger preferredFramesPerSecond;
/// The number of frames a second there are.
@property (nonatomic, readonly) NSInteger framesPerSecond;
/// Whether nothing is drawn for now.
@property (nonatomic, getter=isPaused) BOOL paused;
/// How many frames were drawn.
@property (nonatomic, readonly) NSInteger framesDisplayed;
/// The seconds since the first frame was due.
@property (nonatomic, readonly) NSTimeInterval timeSinceFirstResume;
/// The seconds since drawing went on last.
@property (nonatomic, readonly) NSTimeInterval timeSinceLastResume;
/// The seconds between the last update and the one before.
@property (nonatomic, readonly) NSTimeInterval timeSinceLastUpdate;
/// The seconds since the last frame was drawn.
@property (nonatomic, readonly) NSTimeInterval timeSinceLastDraw;
/// Whether it pauses when the app is no longer active, as it does at first.
@property (nonatomic) BOOL pauseOnWillResignActive;
/// Whether it goes on when the app is active, as it does at first.
@property (nonatomic) BOOL resumeOnDidBecomeActive;
@end

/// Prepares a controller's frames.
@protocol GLKViewControllerDelegate <NSObject>
@required
/// Called before each frame. A subclass that has an `update` method is asked in place of this.
- (void)glkViewControllerUpdate:(GLKViewController *)controller;
@optional
/// Called before the controller pauses, or goes on.
- (void)glkViewController:(GLKViewController *)controller willPause:(BOOL)pause;
@end

NS_ASSUME_NONNULL_END
