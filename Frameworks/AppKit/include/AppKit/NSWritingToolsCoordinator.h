#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSText.h>

@class NSView;

NS_ASSUME_NONNULL_BEGIN

/// How long a Writing Tools animation runs and what it calls as it goes.
__attribute__((swift_name("NSWritingToolsCoordinator.AnimationParameters"))) @interface NSWritingToolsCoordinatorAnimationParameters : NSObject
/// How long the animation lasts, in seconds.
@property(readonly) CGFloat duration;
/// How long before the animation starts, in seconds.
@property(readonly) CGFloat delay;
/// Called with the progress of the animation, from 0 to 1.
@property(copy, nullable) void (^progressHandler)(float);
/// Called when the animation ends.
@property(copy, nullable) void (^completionHandler)(void);
@end

/// A stretch of a view's text handed to Writing Tools: the text with some
/// context around it, and the part of it to work on.
__attribute__((swift_name("NSWritingToolsCoordinator.Context"))) @interface NSWritingToolsCoordinatorContext : NSObject
/// Makes a context of the text, to work on the range of it.
- (nonnull instancetype)initWithAttributedString:(nonnull NSAttributedString *)attributedString range:(NSRange)range;
/// The text.
@property(readonly, copy) NSAttributedString * _Nonnull attributedString;
/// The part of the text to work on.
@property(readonly) NSRange range;
/// The identifier the coordinator knows the context by, made with it.
@property(readonly, strong) NSUUID * _Nonnull identifier;
/// The part worked on once Writing Tools has looked at it: the range given, until a session changes it.
@property(readonly) NSRange resolvedRange;
@end

/// Connects a view's text with Writing Tools. It keeps what the view asks
/// for and asks its delegate for the text. Whether Writing Tools can be used
/// is up to the system service; without one the coordinator stays inactive.
API_UNAVAILABLE(macCatalyst) @interface NSWritingToolsCoordinator : NSObject
/// Whether Writing Tools can be used: no, unless a Writing Tools service is present.
@property(readonly, class) BOOL isWritingToolsAvailable API_UNAVAILABLE(macCatalyst);
/// Makes a coordinator for the delegate, which is not retained.
- (nonnull instancetype)initWithDelegate:(nullable id<NSWritingToolsCoordinatorDelegate>)delegate API_UNAVAILABLE(macCatalyst);
/// The object that provides the text, not retained.
@property(readonly, weak, nullable) id<NSWritingToolsCoordinatorDelegate> delegate API_UNAVAILABLE(macCatalyst);
/// The view effects are shown in; the view itself when nil.
@property(weak, nullable) NSView *effectContainerView API_UNAVAILABLE(macCatalyst);
/// The view decorations are shown in; the view itself when nil.
@property(weak, nullable) NSView *decorationContainerView API_UNAVAILABLE(macCatalyst);
/// Where a session is: inactive when none runs.
@property(readonly) NSWritingToolsCoordinatorState state API_UNAVAILABLE(macCatalyst);
/// Ends a session that runs; the delegate hears of the change to inactive.
- (void)stopWritingTools API_UNAVAILABLE(macCatalyst);
/// The experience the view asks for; the default to begin with.
@property NSWritingToolsBehavior preferredBehavior API_UNAVAILABLE(macCatalyst);
/// The experience given: none without Writing Tools, the complete one for the default, otherwise the one asked for.
@property(readonly) NSWritingToolsBehavior behavior API_UNAVAILABLE(macCatalyst);
/// The kinds of result the view accepts; the default to begin with.
@property NSWritingToolsResultOptions preferredResultOptions API_UNAVAILABLE(macCatalyst);
/// The kinds of result given: plain and rich text, lists and tables for the default, otherwise those asked for.
@property(readonly) NSWritingToolsResultOptions resultOptions API_UNAVAILABLE(macCatalyst);
/// Whether the markers of lists are part of the text handed over; no to begin with.
@property BOOL includesTextListMarkers API_UNAVAILABLE(macCatalyst);
/// The view changed the text of a context it handed over: the context's text and range follow.
- (void)updateRange:(NSRange)range withText:(nonnull NSAttributedString *)replacementText reason:(NSWritingToolsCoordinatorTextUpdateReason)reason forContextWithIdentifier:(nonnull NSUUID *)contextID __attribute__((swift_name("updateRange(_:with:reason:forContextWithIdentifier:)"))) API_UNAVAILABLE(macCatalyst);
/// The view laid the text of a context out again. Nothing is shown here to follow it.
- (void)updateForReflowedTextInContextWithIdentifier:(nonnull NSUUID *)contextID __attribute__((swift_name("updateForReflowedTextInContextWithIdentifier(_:)"))) API_UNAVAILABLE(macCatalyst);
/// Starts an animation of the range, returning its identifier; nil without Writing Tools.
- (nullable NSUUID *)startTextAnimation:(NSWritingToolsCoordinatorTextAnimation)textAnimation forRange:(NSRange)range inContext:(nonnull NSWritingToolsCoordinatorContext *)context writingDirection:(NSWritingDirection)writingDirection __attribute__((swift_name("startTextAnimation(_:for:in:writingDirection:)"))) API_UNAVAILABLE(macCatalyst);
/// Stops the animations with the identifiers.
- (void)cancelTextAnimationsWithIdentifiers:(nonnull NSArray<NSUUID *> *)identifiers __attribute__((swift_name("cancelTextAnimations(identifiers:)"))) API_UNAVAILABLE(macCatalyst);
/// Shows the grammar suggestions for the range; no without Writing Tools.
- (BOOL)showGrammarPresentationForRange:(NSRange)range inContext:(nonnull NSWritingToolsCoordinatorContext *)context API_UNAVAILABLE(macCatalyst);
@end

/// References the system declares as not retained, whose accessors are
/// written in Objective-C over what the Swift class keeps.
@interface NSWritingToolsCoordinator (UnretainedReferences)
/// The view the coordinator works for, not retained.
@property(readonly, weak, nullable) __kindof NSView *view API_UNAVAILABLE(macCatalyst);
@end

/// A picture of some of a view's text, used while Writing Tools animates it.
API_UNAVAILABLE(macCatalyst) @interface NSTextPreview : NSObject
/// Makes a preview of the image placed at the frame, with the rectangles of the text in it.
- (nonnull instancetype)initWithSnapshotImage:(nonnull CGImageRef)snapshotImage presentationFrame:(NSRect)presentationFrame candidateRects:(nonnull NSArray<NSValue *> *)candidateRects API_UNAVAILABLE(macCatalyst);
/// Makes a preview of the image placed at the frame.
- (nonnull instancetype)initWithSnapshotImage:(nonnull CGImageRef)snapshotImage presentationFrame:(NSRect)presentationFrame API_UNAVAILABLE(macCatalyst);
/// The picture.
@property(readonly) CGImageRef _Nonnull previewImage API_UNAVAILABLE(macCatalyst);
/// Where the picture goes, in the view's coordinates.
@property(readonly) NSRect presentationFrame API_UNAVAILABLE(macCatalyst);
/// The rectangles of the text in the picture; empty when none were given.
@property(readonly) NSArray<NSValue *> * _Nonnull candidateRects API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
