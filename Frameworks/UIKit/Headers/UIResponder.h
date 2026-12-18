#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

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

@end

NS_ASSUME_NONNULL_END
