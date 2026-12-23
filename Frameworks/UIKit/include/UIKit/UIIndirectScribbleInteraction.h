#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIInteraction.h>
#import <UIKit/UIResponder.h>

NS_ASSUME_NONNULL_BEGIN

@protocol UIIndirectScribbleInteractionDelegate, UITextInput;

/// Lets handwriting start over a view that is not itself a text input, by
/// having the delegate name the elements written in and focus their inputs.
/// Writing never begins here.
API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos) NS_REFINED_FOR_SWIFT NS_SWIFT_UI_ACTOR
@interface UIIndirectScribbleInteraction : NSObject <UIInteraction>
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// An interaction with the delegate.
- (instancetype)initWithDelegate:(id<UIIndirectScribbleInteractionDelegate>)delegate NS_DESIGNATED_INITIALIZER;
/// The object that names elements; not retained.
@property (nonatomic, weak, nullable, readonly) id<UIIndirectScribbleInteractionDelegate> delegate;
/// Whether the user is writing in an element; never here.
@property (nonatomic, readonly, getter=isHandlingWriting) BOOL handlingWriting;
/// The view the interaction was added to; not retained. Declared again
/// here, without the protocol's weak, so that Swift can give it as a
/// computed property.
@property (nonatomic, nullable, readonly) __kindof UIView *view;
@end

/// What names an element that can be written in.
typedef id<NSCopying, NSObject> UIScribbleElementIdentifier NS_REFINED_FOR_SWIFT API_UNAVAILABLE(watchos);

/// Names and focuses the elements an indirect scribble interaction writes in.
API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos) API_UNAVAILABLE(visionos) NS_REFINED_FOR_SWIFT NS_SWIFT_UI_ACTOR
@protocol UIIndirectScribbleInteractionDelegate <NSObject>
/// Gives the elements in the rectangle.
- (void)indirectScribbleInteraction:(UIIndirectScribbleInteraction *)interaction requestElementsInRect:(CGRect)rect completion:(void(^)(NSArray<UIScribbleElementIdentifier> *elements))completion;
/// Whether the element's input holds focus.
- (BOOL)indirectScribbleInteraction:(UIIndirectScribbleInteraction *)interaction isElementFocused:(UIScribbleElementIdentifier)elementIdentifier;
/// The element's frame in the view.
- (CGRect)indirectScribbleInteraction:(UIIndirectScribbleInteraction *)interaction frameForElement:(UIScribbleElementIdentifier)elementIdentifier;
/// Focuses the element's input and gives it.
- (void)indirectScribbleInteraction:(UIIndirectScribbleInteraction *)interaction focusElementIfNeeded:(UIScribbleElementIdentifier)elementIdentifier referencePoint:(CGPoint)focusReferencePoint completion:(void(^)(UIResponder<UITextInput> * _Nullable focusedInput))completion;
@optional
/// Whether focusing the element waits until writing pauses.
- (BOOL)indirectScribbleInteraction:(UIIndirectScribbleInteraction *)interaction shouldDelayFocusForElement:(UIScribbleElementIdentifier)elementIdentifier;
/// Writing is about to begin in the element.
- (void)indirectScribbleInteraction:(UIIndirectScribbleInteraction *)interaction willBeginWritingInElement:(UIScribbleElementIdentifier)elementIdentifier;
/// Writing in the element finished.
- (void)indirectScribbleInteraction:(UIIndirectScribbleInteraction *)interaction didFinishWritingInElement:(UIScribbleElementIdentifier)elementIdentifier;
@end

NS_ASSUME_NONNULL_END
