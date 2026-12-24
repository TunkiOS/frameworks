#import <Foundation/Foundation.h>
#import <UIKit/UITextInput.h>

NS_ASSUME_NONNULL_BEGIN

@class UIBarButtonItem, UIBarButtonItemGroup;

/// One phrase of dictated text, with the other readings the recognizer found for it.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(5.1)) API_UNAVAILABLE(watchos)
@interface UIDictationPhrase : NSObject {
    @private
        NSString *_text;
        NSArray * __nullable _alternativeInterpretations;
}
/// Other readings, likeliest first, or nil when there are none.
@property (nullable, nonatomic, readonly) NSArray<NSString *> *alternativeInterpretations;
@end

/// The phrase's text. It is declared apart from the class so that its
/// implementation can answer nil, as a phrase made outside dictation does.
API_AVAILABLE(ios(5.1)) API_UNAVAILABLE(watchos)
@interface UIDictationPhrase (UIDictationPhraseText)
/// The likeliest reading of the phrase; nil for a phrase made outside dictation.
@property (nonatomic, readonly) NSString *text;
@end

/// The groups of bar button items a responder shows in the keyboard's shortcuts bar.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(9.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos)
@interface UITextInputAssistantItem : NSObject
/// Whether the person may hide the shortcuts bar; YES at first.
@property (nonatomic, readwrite, assign) BOOL allowsHidingShortcuts API_UNAVAILABLE(visionos);
/// The groups at the leading end of the bar.
@property (nonatomic, readwrite, copy) NSArray<UIBarButtonItemGroup *> *leadingBarButtonGroups API_UNAVAILABLE(visionos);
/// The groups at the trailing end of the bar.
@property (nonatomic, readwrite, copy) NSArray<UIBarButtonItemGroup *> *trailingBarButtonGroups API_UNAVAILABLE(visionos);
/// The button visionOS shows beside the keyboard's text preview.
@property (nullable, nonatomic, strong) UIBarButtonItem *keyboardActionButtonItem NS_SWIFT_NAME(keyboardAction) API_AVAILABLE(visionos(2.0));
@end

/// A stand-in for text that is still coming, such as a picture being inserted.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos)
@interface UITextPlaceholder : NSObject
/// The rectangles the placeholder covers; none for the base class.
@property (nonatomic, readonly) NSArray<UITextSelectionRect *> *rects;
@end

/// A keyboard the person can type with, named by its language.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(4.2)) API_UNAVAILABLE(watchos)
@interface UITextInputMode : NSObject <NSSecureCoding>
/// The BCP 47 language the mode types in, or a name such as "emoji" or "dictation" for one with no language.
@property (nullable, nonatomic, readonly, strong) NSString *primaryLanguage;
/// The modes the person has turned on.
@property (class, nonatomic, readonly) NSArray<UITextInputMode *> *activeInputModes;
@end

/// The mode in use, from before UIResponder's textInputMode.
@interface UITextInputMode (UITextInputModeCurrent)
/// The mode in use, the first of the active modes.
+ (nullable UITextInputMode *)currentInputMode API_DEPRECATED("", ios(4.2, 7.0)) API_UNAVAILABLE(tvos, visionos, watchos);
@end

/// What kinds of input a text input expects, which the system may use to choose a keyboard.
API_AVAILABLE(ios(16.4)) API_UNAVAILABLE(watchos)
@interface UITextInputContext : NSObject
/// Whether Apple Pencil input is expected.
@property (nonatomic, readwrite, getter=isPencilInputExpected) BOOL pencilInputExpected;
/// Whether dictation is expected.
@property (nonatomic, readwrite, getter=isDictationInputExpected) BOOL dictationInputExpected;
/// Whether input from a hardware keyboard is expected.
@property (nonatomic, readwrite, getter=isHardwareKeyboardInputExpected) BOOL hardwareKeyboardInputExpected;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// A context for the text input being edited now, with nothing expected.
+ (null_unspecified UITextInputContext *)current;
@end

NS_ASSUME_NONNULL_END
