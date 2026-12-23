#import <Foundation/Foundation.h>
#import <UIKit/UIInteraction.h>
#import <UIKit/UIView.h>
#import <UIKit/UITextInput.h>

#import <UIKit/NSParagraphStyle.h>

NS_ASSUME_NONNULL_BEGIN

@class UITextInteraction, UITextSelectionDisplayInteraction, UIWindowScene, UIGestureRecognizer, UIBezierPath, UITextSelectionRect;
@protocol UIWritingToolsCoordinatorDelegate, UITextFormattingCoordinatorDelegate;

/// Whether a text interaction edits text or only selects it.
typedef NS_ENUM(NSInteger, UITextInteractionMode) {
    /// The text can be selected and changed.
    UITextInteractionModeEditable,
    /// The text can be selected only.
    UITextInteractionModeNonEditable,
} API_UNAVAILABLE(watchos);

/// What a text interaction asks and tells as gestures begin and end.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@protocol UITextInteractionDelegate <NSObject>
@optional
/// Whether a gesture at a point may start.
- (BOOL)interactionShouldBegin:(UITextInteraction *)interaction atPoint:(CGPoint)point;
/// A gesture is starting.
- (void)interactionWillBegin:(UITextInteraction *)interaction;
/// A gesture has ended.
- (void)interactionDidEnd:(UITextInteraction *)interaction;
@end

/// The system's selection and editing gestures for a custom text view. There are no touch gestures here, so it adds
/// none.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UITextInteraction : NSObject <UIInteraction>
/// An interaction for a mode.
- (instancetype)initWithCompatMode:(UITextInteractionMode)mode NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatMode:));
/// The view the interaction is added to.
@property (nonatomic, nullable, readonly) UIView *view;
/// The delegate; not retained.
@property (nonatomic, weak, nullable) id <UITextInteractionDelegate> delegate;
/// The text the gestures act on; not retained.
@property (nonatomic, weak, nullable) UIResponder <UITextInput> *textInput;
/// The mode the interaction was made for.
@property (nonatomic, readonly) UITextInteractionMode textInteractionMode;
/// Gestures other gestures should wait for; none here.
@property (nonatomic, readonly) NSArray <UIGestureRecognizer *> *gesturesForFailureRequirements;
@end

/// The factory of text interactions.
@interface UITextInteraction (UITextInteractionFactories)
/// An interaction for a mode.
+ (instancetype)textInteractionForMode:(UITextInteractionMode)mode;
@end

/// A view that shows the insertion point.
API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UITextCursorView <UICoordinateSpace>
/// Whether the insertion point blinks.
@property (nonatomic, readwrite, getter=isBlinking) BOOL blinking;
/// Starts the blink over.
- (void)resetBlinkAnimation;
@end

/// A view that shows one end of a selection.
API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UITextSelectionHandleView <UICoordinateSpace>
/// The edge of the selection the handle stands at.
@property (nonatomic, assign) NSDirectionalRectEdge direction;
/// Whether the handle is for vertical text.
@property (nonatomic, readonly, getter=isVertical) BOOL vertical;
/// A shape drawn in place of the standard one.
@property (nonatomic, nullable, strong) UIBezierPath *customShape;
/// The frame the handle wants for the end of the selection it marks.
- (CGRect)preferredFrameForRect:(CGRect)rect;
@end

/// A view that shades selected text.
API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UITextSelectionHighlightView <UICoordinateSpace>
/// The rectangles shaded.
@property (nonatomic, strong) NSArray<UITextSelectionRect *> *selectionRects;
@end

/// Where a selection display puts the views it shows under the text.
API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UITextSelectionDisplayInteractionDelegate <NSObject>
@optional
/// The view the highlight goes in; nil for the interaction's own view.
- (nullable UIView *)selectionContainerViewBelowTextForSelectionDisplayInteraction:(UITextSelectionDisplayInteraction *)interaction;
@end

/// Shows the insertion point, the selection handles and the highlight of a custom text view.
API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UITextSelectionDisplayInteraction : NSObject <UIInteraction>
/// The view the interaction is added to.
@property (nonatomic, nullable, readonly) UIView *view;
/// Whether the views show; YES at first.
@property (nonatomic, readwrite, assign, getter=isActivated) BOOL activated;
/// The text whose selection is shown; not retained.
@property (nonatomic, weak, readonly) id<UITextInput> textInput;
/// The delegate; not retained.
@property (nonatomic, weak, readonly) id<UITextSelectionDisplayInteractionDelegate> delegate;
/// The insertion point view.
@property (nonatomic, strong) UIView<UITextCursorView> *cursorView;
/// The highlight view.
@property (nonatomic, strong) UIView<UITextSelectionHighlightView> *highlightView;
/// The two handle views.
@property (nonatomic, strong) NSArray<UIView<UITextSelectionHandleView> *> *handleViews;
/// An interaction showing the selection of some text.
- (instancetype)initWithTextInput:(id<UITextInput>)textInput delegate:(id<UITextSelectionDisplayInteractionDelegate>)delegate NS_DESIGNATED_INITIALIZER;
/// Places the views for the current selection.
- (void)layoutManagedSubviews;
/// Asks for the views to be placed again.
- (void)setNeedsSelectionUpdate;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// The system's insertion point view: a thin bar in the tint color.
API_UNAVAILABLE(watchos)
@interface UIStandardTextCursorView : UIView <UITextCursorView>
/// A cursor view at a frame.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reads a cursor view from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Whether the bar blinks; NO at first.
@property (nonatomic, readwrite, getter=isBlinking) BOOL blinking;
/// Starts the blink over.
- (void)resetBlinkAnimation;
@end

/// The magnifier shown while moving the insertion point. None is shown here, so no session begins.
API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(visionos, watchos) NS_SWIFT_UI_ACTOR
@interface UITextLoupeSession : NSObject
/// A session showing the magnifier at a point; nil here.
+ (nullable instancetype)beginLoupeSessionAtPoint:(CGPoint)point fromSelectionWidgetView:(nullable UIView *)selectionWidget inView:(UIView *)interactionView;
/// Moves the magnifier.
- (void)moveToPoint:(CGPoint)point withCaretRect:(CGRect)caretRect trackingCaret:(BOOL)tracksCaret;
/// Puts the magnifier away.
- (void)invalidate;
@end

/// Moves an insertion point view to where a drop would land.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UITextCursorDropPositionAnimator : NSObject
/// The insertion point view moved.
@property (nonatomic, readonly) UIView<UITextCursorView> *cursorView;
/// The text the drop would go into.
@property (nonatomic, readonly) UIView<UITextInput> *textInput;
/// An animator for a cursor view over some text.
- (instancetype)initWithTextCursorView:(UIView<UITextCursorView> *)cursorView textInput:(UIView<UITextInput> *)textInput NS_DESIGNATED_INITIALIZER;
/// Shows or hides the cursor view.
- (void)setCursorVisible:(BOOL)visible animated:(BOOL)animated;
/// Moves the cursor view to the caret rectangle of a position.
- (void)placeCursorAtPosition:(UITextPosition *)position animated:(BOOL)animated;
/// Runs changes, then the completion.
- (void)animateAlongsideChanges:(void (^ __nullable)(void))animation completion:(void (^ __nullable)(void))completion NS_SWIFT_NAME(animate(alongsideChanges:completion:));
- (instancetype)init NS_UNAVAILABLE;
@end

/// Keeps a window scene's font panel in step with the selected text. There is no font panel here.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UITextFormattingCoordinator : NSObject
/// The object that applies font changes to the text; not retained.
@property (nullable, nonatomic, weak) id<UITextFormattingCoordinatorDelegate> delegate;
/// Whether the font panel shows; NO here.
@property (class, readonly, getter=isFontPanelVisible) BOOL fontPanelVisible;
/// A coordinator for a window scene.
- (instancetype)initWithWindowScene:(UIWindowScene *)windowScene NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
/// Tells the font panel the attributes of the selection, and whether it holds more than one set.
- (void)setSelectedAttributes:(NSDictionary<NSAttributedStringKey, id> *)attributes isMultiple:(BOOL)flag;
/// Shows or hides the font panel; nothing happens here.
+ (void)toggleFontPanel:(id)sender;
@end

/// The coordinator of a window scene.
@interface UITextFormattingCoordinator (UITextFormattingCoordinatorFactories)
/// The coordinator of a window scene, the same one each time.
+ (instancetype)textFormattingCoordinatorForWindowScene:(UIWindowScene *)windowScene;
@end

/// Where a Writing Tools session is.
typedef NS_ENUM(NSInteger, UIWritingToolsCoordinatorState) {
    /// No session.
    UIWritingToolsCoordinatorStateInactive,
    /// Writing Tools shows its own panel.
    UIWritingToolsCoordinatorStateNoninteractive,
    /// Writing Tools edits in place and has delivered its results.
    UIWritingToolsCoordinatorStateInteractiveResting,
    /// Writing Tools edits in place and is still changing the text.
    UIWritingToolsCoordinatorStateInteractiveStreaming,
} API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIWritingToolsCoordinator.State);

/// Why text changed outside Writing Tools.
typedef NS_ENUM(NSInteger, UIWritingToolsCoordinatorTextUpdateReason) {
    /// The person typed.
    UIWritingToolsCoordinatorTextUpdateReasonTyping,
    /// An undo or redo.
    UIWritingToolsCoordinatorTextUpdateReasonUndoRedo,
} API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIWritingToolsCoordinator.TextUpdateReason);

/// The effects Writing Tools asks a text view to show over its text.
typedef NS_ENUM(NSInteger, UIWritingToolsCoordinatorTextAnimation) {
    /// Text waiting for a result.
    UIWritingToolsCoordinatorTextAnimationAnticipate,
    /// Text about to be replaced fading out.
    UIWritingToolsCoordinatorTextAnimationRemove,
    /// Replacement text fading in.
    UIWritingToolsCoordinatorTextAnimationInsert,
    /// Grammar problems shown for the first time.
    UIWritingToolsCoordinatorTextAnimationIndicateGrammar = 10,
} API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIWritingToolsCoordinator.TextAnimation);

/// A short English name of a text animation, for logs.
FOUNDATION_EXPORT NSString *UIWritingToolsCoordinatorTextAnimationDebugDescription(UIWritingToolsCoordinatorTextAnimation animationType) API_AVAILABLE(ios(18.2), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);

/// A piece of a text view's text handed to Writing Tools, with the range of it to work on.
API_UNAVAILABLE(tvos, watchos) NS_SWIFT_SENDABLE NS_SWIFT_NAME(UIWritingToolsCoordinator.Context)
@interface UIWritingToolsCoordinatorContext : NSObject
/// Makes a context of a copy of an attributed string and a range in it.
- (instancetype)initWithAttributedString:(NSAttributedString *)attributedString range:(NSRange)range NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
/// The text.
@property (nonatomic, copy, readonly) NSAttributedString *attributedString;
/// The range the context was made with.
@property (nonatomic, readonly) NSRange range;
/// A new identifier for every context.
@property (nonatomic, strong, readonly) NSUUID *identifier;
/// The range Writing Tools works on; none until Writing Tools has looked at the text.
@property (nonatomic, readonly) NSRange resolvedRange;
@end

/// Connects a text view to Writing Tools. Writing Tools is not available here: the coordinator stays inactive and
/// asks its delegate nothing.
API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIWritingToolsCoordinator : NSObject <UIInteraction>
/// Whether Writing Tools can be used; NO here.
@property (class, nonatomic, assign, readonly) BOOL isWritingToolsAvailable;
/// A coordinator for a delegate.
- (instancetype)initWithDelegate:(nullable id <UIWritingToolsCoordinatorDelegate>)delegate;
/// The view the coordinator is added to.
@property (nonatomic, nullable, readonly) UIView *view;
/// The delegate; not retained.
@property (nonatomic, weak, nullable, readonly) id<UIWritingToolsCoordinatorDelegate> delegate;
/// The view effects are shown in; the coordinator's view when unset.
@property (nonatomic, weak, nullable) UIView *effectContainerView;
/// The view decorations are shown in; the coordinator's view when unset.
@property (nonatomic, weak, nullable) UIView *decorationContainerView;
/// Where Writing Tools is; always inactive here.
@property (nonatomic, readonly) UIWritingToolsCoordinatorState state;
/// Ends any Writing Tools session; there is none here.
- (void)stopWritingTools;
/// The behavior asked for.
@property (nonatomic) UIWritingToolsBehavior preferredBehavior;
/// The behavior given: none here.
@property (nonatomic, readonly) UIWritingToolsBehavior behavior;
/// The kinds of result asked for.
@property (nonatomic) UIWritingToolsResultOptions preferredResultOptions;
/// Whether list markers are passed to Writing Tools.
@property BOOL includesTextListMarkers API_AVAILABLE(ios(26.0));
/// The kinds of result given: none here.
@property (nonatomic, readonly) UIWritingToolsResultOptions resultOptions;
/// Tells the coordinator that text changed outside Writing Tools.
- (void)updateRange:(NSRange)range withText:(NSAttributedString *)replacementText reason:(UIWritingToolsCoordinatorTextUpdateReason)reason forContextWithIdentifier:(NSUUID *)contextID NS_SWIFT_NAME(updateRange(_:with:reason:forContextWithIdentifier:));
/// Tells the coordinator that text was laid out again.
- (void)updateForReflowedTextInContextWithIdentifier:(NSUUID *)contextID NS_SWIFT_NAME(updateForReflowedTextInContextWithIdentifier(_:));
/// Starts an effect over a range of a context; with Writing Tools unavailable no effect starts and the result is nil.
- (nullable NSUUID *)startTextAnimation:(UIWritingToolsCoordinatorTextAnimation)textAnimation forRange:(NSRange)range inContext:(UIWritingToolsCoordinatorContext *)context writingDirection:(NSWritingDirection)writingDirection NS_SWIFT_NAME(startTextAnimation(_:for:in:writingDirection:));
/// Stops the effects with the identifiers; there are none here.
- (void)cancelTextAnimationsWithIdentifiers:(NSArray<NSUUID *> *)identifiers NS_SWIFT_NAME(cancelTextAnimations(identifiers:));
/// Shows the grammar suggestions for a range; with Writing Tools unavailable it shows nothing and returns NO.
- (BOOL)showGrammarPresentationForRange:(NSRange)range inContext:(UIWritingToolsCoordinatorContext *)context;
@end

@class UIMenu, UITextItem;

/// The preview shown with the menu of a text item such as a link.
API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UITextItemMenuPreview : NSObject
/// A preview left to the text view to choose.
+ (instancetype)defaultPreview;
/// A preview showing a view.
- (instancetype)initWithView:(UIView *)view;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// What a text item's menu shows: the menu and, if any, a preview.
API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UITextItem.MenuConfiguration)
@interface UITextItemMenuConfiguration : NSObject
/// A configuration of a menu with the default preview.
+ (instancetype)configurationWithMenu:(UIMenu *)menu;
/// A configuration of a menu with a preview, or none.
+ (instancetype)configurationWithPreview:(nullable UITextItemMenuPreview *)preview menu:(UIMenu *)menu;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
