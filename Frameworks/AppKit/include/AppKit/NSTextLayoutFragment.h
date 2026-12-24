#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSTextElement;
@class NSTextLineFragment;
@class NSTextAttachmentViewProvider;

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// The layout of one element, usually a paragraph: its lines and where they
/// sit in the text container. A text layout manager makes and keeps them.
API_UNAVAILABLE(macCatalyst) @interface NSTextLayoutFragment : NSObject <NSSecureCoding>
/// Makes a fragment of the range of the element, the whole element when nil.
- (nonnull instancetype)initWithTextElement:(nonnull NSTextElement *)textElement range:(nullable NSTextRange *)rangeInElement NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(macCatalyst);
/// Reads a fragment; it has no element and no layout.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(macCatalyst);
- (instancetype)init NS_UNAVAILABLE;
/// The element laid out, not retained.
@property(readonly, weak) NSTextElement * _Nullable textElement API_UNAVAILABLE(macCatalyst);
/// The part of the element laid out.
@property(readonly, strong) NSTextRange * _Nonnull rangeInElement API_UNAVAILABLE(macCatalyst);
/// The lines, top to bottom; none until laid out.
@property(readonly, copy) NSArray<NSTextLineFragment *> * _Nonnull textLineFragments API_UNAVAILABLE(macCatalyst);
/// The line at the distance from the fragment's top; with `requiresExactMatch` off, the nearest line inside the fragment's height.
- (nullable NSTextLineFragment *)textLineFragmentForVerticalOffset:(CGFloat)verticalOffset requiresExactMatch:(BOOL)requiresExactMatch API_UNAVAILABLE(macCatalyst);
/// The line that holds the location; at a line break, the line before it when the affinity is upstream.
- (nullable NSTextLineFragment *)textLineFragmentForTextLocation:(nonnull id<NSTextLocation>)textLocation isUpstreamAffinity:(BOOL)isUpstreamAffinity API_UNAVAILABLE(macCatalyst);
/// The queue the fragment would be laid out on; kept.
@property(strong, nullable) NSOperationQueue *layoutQueue API_UNAVAILABLE(macCatalyst);
/// How far layout has gone: none, or the layout available.
@property(readonly) NSTextLayoutFragmentState state API_UNAVAILABLE(macCatalyst);
/// Drops the lines; the layout manager lays the fragment out again when asked.
- (void)invalidateLayout API_UNAVAILABLE(macCatalyst);
/// Where the fragment sits in the container: from its first line's text to the widest line, top to bottom.
@property(readonly) CGRect layoutFragmentFrame API_UNAVAILABLE(macCatalyst);
/// The rectangle, in the fragment's coordinates, that drawing the fragment touches.
@property(readonly) CGRect renderingSurfaceBounds API_UNAVAILABLE(macCatalyst);
/// Space before the lines' text; 0.
@property(readonly) CGFloat leadingPadding API_UNAVAILABLE(macCatalyst);
/// Space after the lines' text; 0.
@property(readonly) CGFloat trailingPadding API_UNAVAILABLE(macCatalyst);
/// Space above the first line: the paragraph spacing before.
@property(readonly) CGFloat topMargin API_UNAVAILABLE(macCatalyst);
/// Space below the last line: the paragraph spacing after.
@property(readonly) CGFloat bottomMargin API_UNAVAILABLE(macCatalyst);
/// Draws the lines, with the fragment's top left at the point.
- (void)drawAtPoint:(CGPoint)point inContext:(nonnull CGContextRef)context API_UNAVAILABLE(macCatalyst);
/// The view providers of the attachments in the fragment.
@property(readonly, copy) NSArray<NSTextAttachmentViewProvider *> * _Nonnull textAttachmentViewProviders API_UNAVAILABLE(macCatalyst);
/// Where the attachment at the location sits, in the fragment's coordinates; zero when there is none.
- (CGRect)frameForTextAttachmentAtLocation:(nonnull id<NSTextLocation>)location API_UNAVAILABLE(macCatalyst);
@end

/// References the system declares as not retained (weak), read in Objective-C.
@interface NSTextLayoutFragment (UnretainedReferences)
/// The layout manager that made the fragment, not retained.
@property(readonly, weak, nullable) NSTextLayoutManager *textLayoutManager API_UNAVAILABLE(macCatalyst);
@end

#endif

NS_ASSUME_NONNULL_END
