#import <Foundation/Foundation.h>
#import <QuartzCore/CABase.h>
#import <QuartzCore/CAMetalLayer.h>

NS_ASSUME_NONNULL_BEGIN

@class CAMetalDisplayLink;

/// What a Metal display link gives its delegate for one frame.
NS_SWIFT_NAME(CAMetalDisplayLink.Update)
API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0))
@interface CAMetalDisplayLinkUpdate : NSObject
/// The drawable to draw the frame into.
@property (readonly, nonatomic) id<CAMetalDrawable> drawable;
/// When the frame is due, in seconds on the media clock.
@property (readonly, nonatomic) CFTimeInterval targetTimestamp;
/// When the frame is shown, which is the preferred latency's frames after it is due.
@property (readonly, nonatomic) CFTimeInterval targetPresentationTimestamp;
@end

/// What receives each frame of a Metal display link.
API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0))
@protocol CAMetalDisplayLinkDelegate
/// Called once a frame, with the layer's next drawable, while the link is added to a run loop and not paused.
- (void)metalDisplayLink:(CAMetalDisplayLink *)link needsUpdate:(CAMetalDisplayLinkUpdate *)update;
@end

/// A display link that hands its delegate, once a frame, the next drawable
/// of a Metal layer and when the frame is to be shown. A frame whose drawable
/// is not ready is skipped.
API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0))
@interface CAMetalDisplayLink : NSObject

/// Makes a link for a layer.
- (instancetype)initWithMetalLayer:(CAMetalLayer *)layer;
- (instancetype)init NS_UNAVAILABLE;

/// Starts the calls on a run loop, in a mode.
- (void)addToRunLoop:(NSRunLoop *)runloop forMode:(NSRunLoopMode)mode;
/// Stops the calls.
- (void)removeFromRunLoop:(NSRunLoop *)runloop forMode:(NSRunLoopMode)mode;
/// Stops the calls for good.
- (void)invalidate;

/// What receives the frames; not retained.
@property (nonatomic, weak, nullable) id<CAMetalDisplayLinkDelegate> delegate;
/// How many frames ahead the presentation is; 2 at first, at least 1.
@property (nonatomic) float preferredFrameLatency;
/// The range of rates wanted.
@property (nonatomic) CAFrameRateRange preferredFrameRateRange;
/// Whether the calls are held back; no at first.
@property (getter=isPaused, nonatomic) BOOL paused;

@end

NS_ASSUME_NONNULL_END
