#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UITextField.h>
#import <UIKit/UITextView.h>
#import <UIKit/UIFindInteraction.h>
#import <UIKit/UITextSearching.h>

NS_ASSUME_NONNULL_BEGIN

@class UIPasteConfiguration, UIDragInteraction, UIDropInteraction, UIWritingToolsCoordinator;
@class UITextFormattingViewControllerConfiguration, NSTextRange, NSTextViewportLayoutController, NSTextLayoutFragment;
@protocol UITextPasteDelegate, UITextDragDelegate, UITextDropDelegate;

/// The kinds of data a text view turns into links.
typedef NS_OPTIONS(NSUInteger, UIDataDetectorTypes) {
    /// Phone numbers.
    UIDataDetectorTypePhoneNumber = 1 << 0,
    /// URLs.
    UIDataDetectorTypeLink = 1 << 1,
    /// Postal addresses.
    UIDataDetectorTypeAddress API_AVAILABLE(ios(4.0)) = 1 << 2,
    /// Dates and times of events.
    UIDataDetectorTypeCalendarEvent API_AVAILABLE(ios(4.0)) = 1 << 3,
    /// Parcel tracking numbers.
    UIDataDetectorTypeShipmentTrackingNumber API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos) = 1 << 4,
    /// Flight numbers.
    UIDataDetectorTypeFlightNumber API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos) = 1 << 5,
    /// Words the system can look up.
    UIDataDetectorTypeLookupSuggestion API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos) = 1 << 6,
    /// Amounts of money.
    UIDataDetectorTypeMoney API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos) = 1 << 7,
    /// Measurements.
    UIDataDetectorTypePhysicalValue API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos) = 1 << 8,
    /// Nothing.
    UIDataDetectorTypeNone = 0,
    /// Everything.
    UIDataDetectorTypeAll = NSUIntegerMax
} API_UNAVAILABLE(tvos, watchos);

/// When a text view keeps the views of attachments for reuse.
typedef NS_OPTIONS(NSUInteger, UITextAttachmentViewProviderReusePolicy) {
    /// When they scroll out of the viewport.
    UITextAttachmentViewProviderReusePolicyOnScrollingOutOfViewport = 1 << 0,
    /// When the paragraphs holding them are laid out again after an edit.
    UITextAttachmentViewProviderReusePolicyOnEditingInlineParagraphs = 1 << 1,
} API_UNAVAILABLE(watchos);

/// How a view that shows text sizes itself around tall letters.
typedef NS_ENUM(NSInteger, UILetterformAwareSizingRule) {
    /// By the font's line metrics, which suits aligning edges.
    UILetterformAwareSizingRuleTypographic,
    /// Taking in letters that reach above or below the line metrics.
    UILetterformAwareSizingRuleOversize,
} API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);

/// How dragged text is previewed.
typedef NS_OPTIONS(NSInteger, UITextDragOptions) {
    /// The preview keeps the text's colors.
    UITextDragOptionsNone = 0,
    /// The preview drops the text's colors.
    UITextDragOptionStripTextColorFromPreviews = (1 << 0),
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);

/// The pasting, dragging, sizing and state of a text field that sit outside its main interface.
@interface UITextField (UITextFieldEditingSupport)
/// Whether the font follows the content size category.
@property (nonatomic) BOOL adjustsFontForContentSizeCategory;
/// The selection and scroll position, to restore later; a property list.
@property (nonatomic, copy) id interactionState API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);
/// What may be pasted.
@property (nonatomic, copy, nullable) UIPasteConfiguration *pasteConfiguration API_AVAILABLE(ios(11.0));
/// The object that shapes pasted text; not retained.
@property (nonatomic, weak, nullable) id<UITextPasteDelegate> pasteDelegate API_AVAILABLE(ios(11.0));
/// How the field sizes itself around tall letters.
@property (nonatomic) UILetterformAwareSizingRule sizingRule API_AVAILABLE(ios(17.0));
/// Whether text is being dragged from the field.
@property (nonatomic, readonly, getter=isTextDragActive) BOOL textDragActive API_AVAILABLE(ios(11.0));
/// The object that shapes drags of the field's text; not retained.
@property (nonatomic, weak, nullable) id<UITextDragDelegate> textDragDelegate API_AVAILABLE(ios(11.0));
/// The interaction that drags text; none is installed here.
@property (nonatomic, readonly, nullable) UIDragInteraction *textDragInteraction API_AVAILABLE(ios(11.0));
/// How dragged text is previewed.
@property (nonatomic) UITextDragOptions textDragOptions API_AVAILABLE(ios(11.0));
/// Whether text is being dropped on the field.
@property (nonatomic, readonly, getter=isTextDropActive) BOOL textDropActive API_AVAILABLE(ios(11.0));
/// The object that takes drops of text; not retained.
@property (nonatomic, weak, nullable) id<UITextDropDelegate> textDropDelegate API_AVAILABLE(ios(11.0));
/// The interaction that takes dropped text; none is installed here.
@property (nonatomic, readonly, nullable) UIDropInteraction *textDropInteraction API_AVAILABLE(ios(11.0));
@end

/// Find, pasting, dragging, data detectors and the writing tools of a text view.
@interface UITextView (UITextViewEditingSupport)
/// Whether the font follows the content size category.
@property (nonatomic) BOOL adjustsFontForContentSizeCategory;
/// The kinds of writing tools results the view accepts.
@property UIWritingToolsResultOptions allowedWritingToolsResultOptions API_AVAILABLE(ios(18.0));
/// How much the writing tools may do.
@property UIWritingToolsBehavior writingToolsBehavior API_AVAILABLE(ios(18.0));
/// The kinds of data turned into links; none at first. Nothing is detected here.
@property (nonatomic) UIDataDetectorTypes dataDetectorTypes API_UNAVAILABLE(tvos) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The view's find interaction, while find is enabled.
@property (nonatomic, readonly, nullable) UIFindInteraction *findInteraction API_AVAILABLE(ios(16.0));
/// Whether find is enabled; NO at first.
@property (nonatomic, readwrite, getter=isFindInteractionEnabled) BOOL findInteractionEnabled API_AVAILABLE(ios(16.0));
/// The selection and scroll position, to restore later; a property list.
@property (nonatomic, copy) id interactionState API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);
/// What may be pasted.
@property (nonatomic, copy, nullable) UIPasteConfiguration *pasteConfiguration API_AVAILABLE(ios(11.0));
/// The object that shapes pasted text; not retained.
@property (nonatomic, weak, nullable) id<UITextPasteDelegate> pasteDelegate API_AVAILABLE(ios(11.0));
/// How the view sizes itself around tall letters.
@property (nonatomic) UILetterformAwareSizingRule sizingRule API_AVAILABLE(ios(17.0));
/// The class of writing tools coordinator the view makes.
@property (nonatomic, readonly) Class subclassForWritingToolsCoordinator API_AVAILABLE(ios(18.2));
/// Whether text is being dragged from the view.
@property (nonatomic, readonly, getter=isTextDragActive) BOOL textDragActive API_AVAILABLE(ios(11.0));
/// The object that shapes drags of the view's text; not retained.
@property (nonatomic, weak, nullable) id<UITextDragDelegate> textDragDelegate API_AVAILABLE(ios(11.0));
/// The interaction that drags text; none is installed here.
@property (nonatomic, readonly, nullable) UIDragInteraction *textDragInteraction API_AVAILABLE(ios(11.0));
/// How dragged text is previewed.
@property (nonatomic) UITextDragOptions textDragOptions API_AVAILABLE(ios(11.0));
/// Whether text is being dropped on the view.
@property (nonatomic, readonly, getter=isTextDropActive) BOOL textDropActive API_AVAILABLE(ios(11.0));
/// The object that takes drops of text; not retained.
@property (nonatomic, weak, nullable) id<UITextDropDelegate> textDropDelegate API_AVAILABLE(ios(11.0));
/// The interaction that takes dropped text; none is installed here.
@property (nonatomic, readonly, nullable) UIDropInteraction *textDropInteraction API_AVAILABLE(ios(11.0));
/// The formatting panel's configuration.
@property (nonatomic, nullable, readwrite, copy) UITextFormattingViewControllerConfiguration *textFormattingConfiguration API_AVAILABLE(ios(18.0), visionos(26.0)) API_UNAVAILABLE(macCatalyst) API_UNAVAILABLE(watchos, tvos);
/// The attributes highlighted text is drawn with; the tint color as the text color at first.
@property (nonatomic, copy, null_resettable) NSDictionary<NSAttributedStringKey, id> *textHighlightAttributes API_AVAILABLE(ios(18.0));
/// Whether the writing tools are working on the text; never here.
@property (nonatomic, readonly, getter=isWritingToolsActive) BOOL writingToolsActive API_AVAILABLE(ios(18.0));
/// The writing tools coordinator, one of the view's interactions.
@property (nonatomic, readonly) UIWritingToolsCoordinator *writingToolsCoordinator API_AVAILABLE(ios(18.2));

/// Fills the background of highlighted text in a range, at an origin, in the current context.
- (void)drawTextHighlightBackgroundForTextRange:(NSTextRange *)textRange origin:(CGPoint)origin API_AVAILABLE(ios(18.0));
/// Says when attachment views of a kind are kept for reuse.
- (void)registerTextAttachmentViewProviderReusePolicy:(UITextAttachmentViewProviderReusePolicy)policy forTextAttachmentViewProviderType:(Class)viewProviderType API_AVAILABLE(ios(27.0));

/// The session for a find in the view: a text searching session over the view.
- (nullable UIFindSession *)findInteraction:(UIFindInteraction *)interaction sessionForView:(UIView *)view API_AVAILABLE(ios(16.0));
/// The order of two matches in the text.
- (NSComparisonResult)compareFoundRange:(UITextRange *)foundRange toRange:(UITextRange *)toRange inDocument:(nullable UITextSearchDocumentIdentifier)document NS_SWIFT_NAME(__compareFoundRange(_:toRange:inDocument:)) API_AVAILABLE(ios(16.0));
/// Finds a string in the text, reporting each match and then the end.
- (void)performTextSearchWithQueryString:(NSString *)string usingOptions:(UITextSearchOptions *)options resultAggregator:(id<UITextSearchAggregator>)aggregator NS_SWIFT_NAME(__performTextSearch(queryString:usingOptions:resultAggregator:)) API_AVAILABLE(ios(16.0));
/// Marks a match; marks are drawn, not written into the text.
- (void)decorateFoundTextRange:(UITextRange *)range inDocument:(nullable UITextSearchDocumentIdentifier)document usingStyle:(UITextSearchFoundTextStyle)style NS_SWIFT_NAME(__decorateFoundTextRange(_:inDocument:usingStyle:)) API_AVAILABLE(ios(16.0));
/// Whether matches may be replaced: whether the view is editable.
@property (nonatomic, readonly) BOOL supportsTextReplacement API_AVAILABLE(ios(16.0));
/// Replaces one match.
- (void)replaceFoundTextInRange:(UITextRange *)range inDocument:(nullable UITextSearchDocumentIdentifier)document withText:(NSString *)replacementText NS_SWIFT_NAME(__replaceFoundText(in:inDocument:withText:)) API_AVAILABLE(ios(16.0));
/// Brings a match into view.
- (void)scrollRangeToVisible:(UITextRange *)range inDocument:(nullable UITextSearchDocumentIdentifier)document NS_SWIFT_NAME(__scrollRangeToVisible(_:inDocument:)) API_AVAILABLE(ios(16.0));

/// Lets the view set up the layer a fragment is drawn in; subclasses call super.
- (void)textViewportLayoutController:(NSTextViewportLayoutController *)textViewportLayoutController configureRenderingSurfaceForTextLayoutFragment:(NSTextLayoutFragment *)textLayoutFragment API_AVAILABLE(ios(27.0)) NS_REQUIRES_SUPER;
/// The visible bounds the viewport is laid out for; subclasses call super.
- (CGRect)viewportBoundsForTextViewportLayoutController:(NSTextViewportLayoutController *)textViewportLayoutController API_AVAILABLE(ios(27.0)) NS_REQUIRES_SUPER;
/// Called before the viewport is laid out.
- (void)textViewportLayoutControllerWillLayout:(NSTextViewportLayoutController *)textViewportLayoutController API_AVAILABLE(ios(27.0));
/// Called after the viewport is laid out.
- (void)textViewportLayoutControllerDidLayout:(NSTextViewportLayoutController *)textViewportLayoutController API_AVAILABLE(ios(27.0));
/// Called when the viewport is asked to lay out again.
- (void)textViewportLayoutControllerReceivedSetNeedsLayout:(NSTextViewportLayoutController *)textViewportLayoutController API_AVAILABLE(ios(27.0));
@end

/// Clearing the marks of a find in a text view.
@interface UITextView (UITextViewFindDecorations)
/// Takes away every mark.
- (void)clearAllDecoratedFoundText API_AVAILABLE(ios(16.0));
@end

NS_ASSUME_NONNULL_END
