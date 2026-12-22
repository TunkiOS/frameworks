#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class NSTextLayoutFragment;
@class NSTextAttachmentViewProvider, NSTextElement, NSTextLayoutManager, NSTextLineFragment, NSTextRange;
@protocol NSTextLocation, NSTextViewportRenderingSurfaceKey;

/// Choices for walking layout fragments.
typedef NS_OPTIONS(NSUInteger, NSTextLayoutFragmentEnumerationOptions) {
    /// No choices.
    NSTextLayoutFragmentEnumerationOptionsNone = 0,
    /// From end to start.
    NSTextLayoutFragmentEnumerationOptionsReverse = (1 << 0),
    /// Fragments may give estimated sizes instead of being laid out.
    NSTextLayoutFragmentEnumerationOptionsEstimatesSize = (1 << 1),
    /// Each fragment is laid out before the block sees it.
    NSTextLayoutFragmentEnumerationOptionsEnsuresLayout = (1 << 2),
    /// An empty line is added after a document that ends in a line break.
    NSTextLayoutFragmentEnumerationOptionsEnsuresExtraLineFragment = (1 << 3),
} API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSTextLayoutFragment.EnumerationOptions);

/// How far a layout fragment has been laid out.
typedef NS_ENUM(NSUInteger, NSTextLayoutFragmentState) {
    /// Nothing is known yet.
    NSTextLayoutFragmentStateNone = 0,
    /// Its size is estimated.
    NSTextLayoutFragmentStateEstimatedUsageBounds = 1,
    /// Its size is worked out.
    NSTextLayoutFragmentStateCalculatedUsageBounds = 2,
    /// Its lines are laid out.
    NSTextLayoutFragmentStateLayoutAvailable = 3,
} API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSTextLayoutFragment.State);

/// The layout of one element of a TextKit 2 document: its lines and where they sit.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface NSTextLayoutFragment : NSObject <NSSecureCoding, NSTextViewportRenderingSurfaceKey>
/// Makes a fragment for the element, over a range of it or all of it when nil.
- (instancetype)initWithTextElement:(NSTextElement *)textElement range:(nullable NSTextRange *)rangeInElement NS_DESIGNATED_INITIALIZER;
/// Reads a fragment from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The element laid out, not retained.
@property (weak, readonly) NSTextElement *textElement;
/// The part of the element laid out.
@property (strong, readonly) NSTextRange *rangeInElement;
/// The lines of the fragment.
@property (copy, readonly) NSArray<NSTextLineFragment *> *textLineFragments;
/// The line at a height in the fragment; without an exact match the nearest line is given.
- (nullable NSTextLineFragment *)textLineFragmentForVerticalOffset:(CGFloat)verticalOffset requiresExactMatch:(BOOL)requiresExactMatch API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The line holding a location; at a line's edge the affinity picks the line before or after.
- (nullable NSTextLineFragment *)textLineFragmentForTextLocation:(id <NSTextLocation>)textLocation isUpstreamAffinity:(BOOL)isUpstreamAffinity API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The queue the fragment is laid out on, or nil for the caller's.
@property (nullable, strong) NSOperationQueue *layoutQueue;
/// How far the fragment has been laid out.
@property (readonly) NSTextLayoutFragmentState state;
/// Drops the fragment's lines so they are made again.
- (void)invalidateLayout;
/// Where the fragment sits in its container.
@property (readonly) CGRect layoutFragmentFrame;
/// The area the fragment draws in, relative to its frame's origin.
@property (readonly) CGRect renderingSurfaceBounds;
/// Space before the text on each line.
@property (readonly) CGFloat leadingPadding;
/// Space after the text on each line.
@property (readonly) CGFloat trailingPadding;
/// Space above the first line.
@property (readonly) CGFloat topMargin;
/// Space below the last line.
@property (readonly) CGFloat bottomMargin;
/// Draws the fragment with its frame's origin at the point.
- (void)drawAtPoint:(CGPoint)point inContext:(CGContextRef)context;
/// The view providers of the attachments in the fragment.
@property (copy, readonly) NSArray<NSTextAttachmentViewProvider *> *textAttachmentViewProviders;
/// Where the attachment at a location sits in the fragment.
- (CGRect)frameForTextAttachmentAtLocation:(id <NSTextLocation>)location;
@end

@interface NSTextLayoutFragment (UnretainedReferences)
/// The layout manager that made the fragment, not retained.
@property (nullable, weak, readonly) NSTextLayoutManager *textLayoutManager API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
@end

NS_ASSUME_NONNULL_END
