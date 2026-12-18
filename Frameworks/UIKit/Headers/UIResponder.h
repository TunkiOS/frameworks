#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIEvent.h>
#import <UIKit/UITouch.h>

NS_ASSUME_NONNULL_BEGIN

/// The base of everything that can take part in event handling: it knows
/// the next object up the responder chain, and whether it is the first
/// responder, where keyboard and action messages arrive first.
NS_SWIFT_UI_ACTOR
@interface UIResponder : NSObject

- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The next object up the chain; nil for a plain responder.
@property (nonatomic, readonly, nullable) UIResponder *nextResponder NS_SWIFT_NAME(next);

@property (nonatomic, readonly) BOOL canBecomeFirstResponder;
- (BOOL)becomeFirstResponder;
@property (nonatomic, readonly) BOOL canResignFirstResponder;
- (BOOL)resignFirstResponder;
@property (nonatomic, readonly) BOOL isFirstResponder;

/// Action routing. A responder can perform an action when it implements the
/// selector; the target is the first responder on the chain that can.
- (BOOL)canPerformAction:(SEL)action withSender:(nullable id)sender;
- (nullable id)targetForAction:(SEL)action withSender:(nullable id)sender;

@property (nonatomic, readonly, nullable) NSUndoManager *undoManager;
- (void)reloadInputViews;

/// Editing actions that responders which edit override.
- (void)copy:(nullable id)sender;
- (void)cut:(nullable id)sender;
- (void)paste:(nullable id)sender;
- (void)delete:(nullable id)sender;
- (void)select:(nullable id)sender;
- (void)selectAll:(nullable id)sender;

/// Touch delivery. Each message goes on to the next responder unless the
/// responder overrides it, which is how a touch nobody handles reaches the
/// end of the chain.
- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(nullable UIEvent *)event;
- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(nullable UIEvent *)event;
- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(nullable UIEvent *)event;
- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(nullable UIEvent *)event;
- (void)touchesEstimatedPropertiesUpdated:(NSSet<UITouch *> *)touches;

/// Motion delivery, passed up the chain in the same way.
- (void)motionBegan:(UIEventSubtype)motion withEvent:(nullable UIEvent *)event;
- (void)motionEnded:(UIEventSubtype)motion withEvent:(nullable UIEvent *)event;
- (void)motionCancelled:(UIEventSubtype)motion withEvent:(nullable UIEvent *)event;

@end

NS_ASSUME_NONNULL_END
