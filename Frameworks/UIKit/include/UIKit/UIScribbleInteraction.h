#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIInteraction.h>
#import <UIKit/UIResponder.h>

NS_ASSUME_NONNULL_BEGIN

@protocol UIScribbleInteractionDelegate;

/// Lets the delegate shape how handwriting with a pencil turns into text in
/// a text input. There is no handwriting recognition here: writing never
/// begins and no pencil input is expected.
API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIScribbleInteraction : NSObject <UIInteraction>
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// An interaction with the delegate.
- (instancetype)initWithDelegate:(id<UIScribbleInteractionDelegate>)delegate NS_DESIGNATED_INITIALIZER;
/// The object asked about writing; not retained.
@property (nonatomic, weak, nullable, readonly) id<UIScribbleInteractionDelegate> delegate;
/// Whether the user is writing in the view; never here.
@property (nonatomic, readonly, getter=isHandlingWriting) BOOL handlingWriting;
/// Whether the user is likely to write with a pencil; NO.
@property (nonatomic, readonly, class, getter=isPencilInputExpected) BOOL pencilInputExpected;
/// The view the interaction was added to; not retained. Declared again
/// here, without the protocol's weak, so that Swift can give it as a
/// computed property.
@property (nonatomic, nullable, readonly) __kindof UIView *view;
@end

/// Answers a scribble interaction's questions about writing.
API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos) API_UNAVAILABLE(visionos) NS_SWIFT_UI_ACTOR
@protocol UIScribbleInteractionDelegate <NSObject>
@optional
/// Whether writing may begin at the location.
- (BOOL)scribbleInteraction:(UIScribbleInteraction *)interaction shouldBeginAtLocation:(CGPoint)location NS_SWIFT_NAME(scribbleInteraction(_:shouldBeginAt:));
/// Whether focusing the input waits until writing pauses.
- (BOOL)scribbleInteractionShouldDelayFocus:(UIScribbleInteraction *)interaction;
/// Writing is about to begin.
- (void)scribbleInteractionWillBeginWriting:(UIScribbleInteraction *)interaction;
/// Writing finished.
- (void)scribbleInteractionDidFinishWriting:(UIScribbleInteraction *)interaction;
@end

NS_ASSUME_NONNULL_END
