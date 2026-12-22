#import <Foundation/Foundation.h>

/// How a person acted on a link or attachment in a text view.
typedef NS_ENUM(NSInteger, UITextItemInteraction) {
    /// A tap, which runs the item's default action.
    UITextItemInteractionInvokeDefaultAction,
    /// A press that asks for the item's actions.
    UITextItemInteractionPresentActions,
    /// A press that asks for a preview of the item.
    UITextItemInteractionPreview,
} API_DEPRECATED("UITextItemInteraction has been replaced by text item methods on UITextViewDelegate", ios(10.0, 17.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
