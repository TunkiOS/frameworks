#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIPageControlProgress, UIPageControlTimerProgress;

/// What a page control's progress tells the object that follows it.
API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@protocol UIPageControlProgressDelegate <NSObject>
@optional
/// The progress a page starts at when it becomes the current page; 0 when not answered.
- (float)pageControlProgress:(UIPageControlProgress *)progress initialProgressForPage:(NSInteger)page;
/// Sent when the progress starts or stops being shown.
- (void)pageControlProgressVisibilityDidChange:(UIPageControlProgress *)progress;
@end

/// How far the current page of a page control has gone toward the next one.
API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface UIPageControlProgress : NSObject

/// The object told about the progress.
@property (nonatomic, weak, nullable) id<UIPageControlProgressDelegate> delegate;
/// The progress of the current page, from 0 to 1; other values are brought into that range.
@property (nonatomic, assign) float currentProgress;
/// Whether the progress is shown: true once it has been given to a page control.
@property (nonatomic, assign, readonly, getter=isProgressVisible) BOOL progressVisible;

@end

/// What a timed page control progress tells the object that follows it.
API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@protocol UIPageControlTimerProgressDelegate <UIPageControlProgressDelegate>
@optional
/// Sent each time the timer moves the progress.
- (void)pageControlTimerProgressDidChange:(UIPageControlTimerProgress *)progress;
/// Whether the timer may move on to a page; a no stops the timer.
- (BOOL)pageControlTimerProgress:(UIPageControlTimerProgress *)progress shouldAdvanceToPage:(NSInteger)page;
@end

/// A page control progress that fills over a time and then moves the page control to the next page.
API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface UIPageControlTimerProgress : UIPageControlProgress

/// Makes a timer progress with a time per page; raises unless the time is above zero.
- (instancetype)initWithPreferredDuration:(NSTimeInterval)preferredDuration NS_DESIGNATED_INITIALIZER;

/// The object told about the progress and asked before each page change.
@property (nonatomic, weak, nullable) id<UIPageControlTimerProgressDelegate> delegate;
/// Whether the timer goes back to the first page after the last one, instead of stopping.
@property (nonatomic, assign) BOOL resetsToInitialPageAfterEnd;
/// Whether the timer is moving the progress: it runs while resumed and its page control is in a window.
@property (nonatomic, assign, readonly, getter=isRunning) BOOL running;

/// Starts the timer, or carries on from where it was paused.
- (void)resumeTimer;
/// Stops the timer and keeps the progress where it is.
- (void)pauseTimer;

/// The time each page takes unless it has one of its own.
@property (nonatomic, assign) NSTimeInterval preferredDuration;

/// Gives one page a time of its own.
- (void)setDuration:(NSTimeInterval)duration forPage:(NSInteger)page;
/// The time a page takes: its own, or the preferred duration.
- (NSTimeInterval)durationForPage:(NSInteger)page;

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
