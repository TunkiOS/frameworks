#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UITextInputPasswordRules, UIConversationContext;

/// Which letters the keyboard capitalizes on its own.
typedef NS_ENUM(NSInteger, UITextAutocapitalizationType) {
    /// None.
    UITextAutocapitalizationTypeNone,
    /// The first letter of each word.
    UITextAutocapitalizationTypeWords,
    /// The first letter of each sentence.
    UITextAutocapitalizationTypeSentences,
    /// Every letter.
    UITextAutocapitalizationTypeAllCharacters,
};

/// Whether words are corrected as they are typed.
typedef NS_ENUM(NSInteger, UITextAutocorrectionType) {
    /// As the system decides for the text.
    UITextAutocorrectionTypeDefault,
    /// Never.
    UITextAutocorrectionTypeNo,
    /// Always.
    UITextAutocorrectionTypeYes,
};

/// Whether misspelled words are marked.
typedef NS_ENUM(NSInteger, UITextSpellCheckingType) {
    /// As the system decides for the text.
    UITextSpellCheckingTypeDefault,
    /// Never.
    UITextSpellCheckingTypeNo,
    /// Always.
    UITextSpellCheckingTypeYes,
} API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(watchos);

/// Whether straight quotes become curly ones.
typedef NS_ENUM(NSInteger, UITextSmartQuotesType) {
    /// As the system decides for the text.
    UITextSmartQuotesTypeDefault,
    /// Never.
    UITextSmartQuotesTypeNo,
    /// Always.
    UITextSmartQuotesTypeYes,
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);

/// Whether two hyphens become a dash.
typedef NS_ENUM(NSInteger, UITextSmartDashesType) {
    /// As the system decides for the text.
    UITextSmartDashesTypeDefault,
    /// Never.
    UITextSmartDashesTypeNo,
    /// Always.
    UITextSmartDashesTypeYes,
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);

/// Whether spaces are added and removed around pasted and deleted words.
typedef NS_ENUM(NSInteger, UITextSmartInsertDeleteType) {
    /// As the system decides for the text.
    UITextSmartInsertDeleteTypeDefault,
    /// Never.
    UITextSmartInsertDeleteTypeNo,
    /// Always.
    UITextSmartInsertDeleteTypeYes,
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);

/// Whether the rest of a word is predicted inline.
typedef NS_ENUM(NSInteger, UITextInlinePredictionType) {
    /// As the system decides for the text.
    UITextInlinePredictionTypeDefault,
    /// Never.
    UITextInlinePredictionTypeNo,
    /// Always.
    UITextInlinePredictionTypeYes,
} API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos);

/// Whether a typed math expression is offered its result.
typedef NS_ENUM(NSInteger, UITextMathExpressionCompletionType) {
    /// As the system decides for the text.
    UITextMathExpressionCompletionTypeDefault,
    /// Never.
    UITextMathExpressionCompletionTypeNo,
    /// Always.
    UITextMathExpressionCompletionTypeYes,
} API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(watchos);

/// Whether grammar is checked.
typedef NS_ENUM(NSInteger, UITextGrammarCheckingType) {
    /// As the system decides for the text.
    UITextGrammarCheckingTypeDefault,
    /// Never.
    UITextGrammarCheckingTypeNo,
    /// Always.
    UITextGrammarCheckingTypeYes,
} API_AVAILABLE(ios(27.0));

/// The keys the keyboard offers.
typedef NS_ENUM(NSInteger, UIKeyboardType) {
    /// The ordinary keyboard of the input method.
    UIKeyboardTypeDefault,
    /// Letters of the Latin alphabet.
    UIKeyboardTypeASCIICapable,
    /// Digits and punctuation.
    UIKeyboardTypeNumbersAndPunctuation,
    /// Keys for typing addresses of web pages.
    UIKeyboardTypeURL,
    /// Digits only.
    UIKeyboardTypeNumberPad,
    /// Digits and the symbols of phone numbers.
    UIKeyboardTypePhonePad,
    /// Letters, with a phone pad a key away.
    UIKeyboardTypeNamePhonePad,
    /// Keys for typing email addresses.
    UIKeyboardTypeEmailAddress,
    /// Digits and a decimal point.
    UIKeyboardTypeDecimalPad API_AVAILABLE(ios(4.1)),
    /// Keys for posts that mention people and topics.
    UIKeyboardTypeTwitter API_AVAILABLE(ios(5.0)),
    /// Keys for typing a search or an address.
    UIKeyboardTypeWebSearch API_AVAILABLE(ios(7.0)),
    /// Latin digits only.
    UIKeyboardTypeASCIICapableNumberPad API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos),
    /// The older name of the Latin letters keyboard.
    UIKeyboardTypeAlphabet = UIKeyboardTypeASCIICapable,
};

/// The look of the keyboard.
typedef NS_ENUM(NSInteger, UIKeyboardAppearance) {
    /// The system's look.
    UIKeyboardAppearanceDefault,
    /// Dark.
    UIKeyboardAppearanceDark API_AVAILABLE(ios(7.0)),
    /// Light.
    UIKeyboardAppearanceLight API_AVAILABLE(ios(7.0)),
    /// The older name of the dark look.
    UIKeyboardAppearanceAlert = UIKeyboardAppearanceDark,
};

/// The title of the keyboard's return key.
typedef NS_ENUM(NSInteger, UIReturnKeyType) {
    /// Return.
    UIReturnKeyDefault,
    /// Go.
    UIReturnKeyGo,
    /// Google.
    UIReturnKeyGoogle,
    /// Join.
    UIReturnKeyJoin,
    /// Next.
    UIReturnKeyNext,
    /// Route.
    UIReturnKeyRoute,
    /// Search.
    UIReturnKeySearch,
    /// Send.
    UIReturnKeySend,
    /// Yahoo.
    UIReturnKeyYahoo,
    /// Done.
    UIReturnKeyDone,
    /// Emergency call.
    UIReturnKeyEmergencyCall,
    /// Continue.
    UIReturnKeyContinue API_AVAILABLE(ios(9.0)),
};

/// How much the writing tools may do with the text.
typedef NS_ENUM(NSInteger, UIWritingToolsBehavior) {
    /// Nothing.
    UIWritingToolsBehaviorNone = -1,
    /// As the system decides.
    UIWritingToolsBehaviorDefault = 0,
    /// Everything, rewriting the text in place.
    UIWritingToolsBehaviorComplete,
    /// Only suggestions shown apart from the text.
    UIWritingToolsBehaviorLimited,
} API_AVAILABLE(ios(18.0), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);

/// The kinds of text the writing tools may give back.
typedef NS_OPTIONS(NSUInteger, UIWritingToolsResultOptions) {
    /// As the system decides.
    UIWritingToolsResultDefault = 0,
    /// Plain text.
    UIWritingToolsResultPlainText = 1 << 0,
    /// Text with attributes.
    UIWritingToolsResultRichText = 1 << 1,
    /// Lists.
    UIWritingToolsResultList = 1 << 2,
    /// Tables.
    UIWritingToolsResultTable = 1 << 3,
    /// Text marked with presentation intents.
    UIWritingToolsResultPresentationIntent API_AVAILABLE(ios(26.0), visionos(26.0)) = 1 << 4,
} API_AVAILABLE(ios(18.0), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);

/// The rules a password must follow, in the password rules language, for the keyboard to suggest a password by.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(watchos)
@interface UITextInputPasswordRules : NSObject <NSSecureCoding, NSCopying>
/// The rules, as given.
@property (nonatomic, readonly) NSString *passwordRulesDescriptor;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// Makes rules from a descriptor; the class factory calls it.
- (instancetype)initWithCompatDescriptor:(NSString *)descriptor NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatDescriptor:));
@end

/// The class factory, which Swift reaches as an initializer.
@interface UITextInputPasswordRules (UITextInputPasswordRulesFactories)
/// Rules from a descriptor such as "required: upper; minlength: 8;". The descriptor is kept as it is.
+ (instancetype)passwordRulesWithDescriptor:(NSString *)passwordRulesDescriptor API_AVAILABLE(ios(12.0), macCatalyst(13.1));
@end

/// What a text field holds, such as a name or a one-time code, so the keyboard can offer it.
typedef NSString * UITextContentType NS_TYPED_ENUM;

/// How the keyboard behaves for a text: all of it optional, for the text object to adopt.
NS_SWIFT_UI_ACTOR
@protocol UITextInputTraits <NSObject>
@optional
/// Which letters are capitalized on their own.
@property (nonatomic) UITextAutocapitalizationType autocapitalizationType;
/// Whether words are corrected.
@property (nonatomic) UITextAutocorrectionType autocorrectionType;
/// Whether misspellings are marked.
@property (nonatomic) UITextSpellCheckingType spellCheckingType API_AVAILABLE(ios(5.0));
/// Whether quotes are made curly.
@property (nonatomic) UITextSmartQuotesType smartQuotesType API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);
/// Whether double hyphens become dashes.
@property (nonatomic) UITextSmartDashesType smartDashesType API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);
/// Whether spaces are fixed around pasted and deleted words.
@property (nonatomic) UITextSmartInsertDeleteType smartInsertDeleteType API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);
/// Whether words are predicted inline.
@property (nonatomic) UITextInlinePredictionType inlinePredictionType API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos);
/// Whether math expressions are completed.
@property (nonatomic) UITextMathExpressionCompletionType mathExpressionCompletionType API_AVAILABLE(ios(18.0));
/// Whether grammar is checked.
@property (nonatomic) UITextGrammarCheckingType grammarCheckingType API_AVAILABLE(ios(27.0));
/// The keyboard's keys.
@property (nonatomic) UIKeyboardType keyboardType;
/// The keyboard's look.
@property (nonatomic) UIKeyboardAppearance keyboardAppearance;
/// The return key's title.
@property (nonatomic) UIReturnKeyType returnKeyType;
/// Whether the return key is off while there is no text.
@property (nonatomic) BOOL enablesReturnKeyAutomatically;
/// Whether the text is hidden as it is typed, as for a password.
@property (nonatomic, getter=isSecureTextEntry) BOOL secureTextEntry;
/// What the text holds.
@property (null_unspecified, nonatomic, copy) UITextContentType textContentType API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// The rules a new password must follow.
@property (nullable, nonatomic, copy) UITextInputPasswordRules *passwordRules API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(watchos);
/// How much the writing tools may do.
@property UIWritingToolsBehavior writingToolsBehavior API_AVAILABLE(ios(18.0), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
/// The kinds of text the writing tools may give back.
@property UIWritingToolsResultOptions allowedWritingToolsResultOptions API_AVAILABLE(ios(18.0), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
/// The conversation the text is a reply in.
@property (nonatomic, strong, nullable) UIConversationContext *conversationContext API_AVAILABLE(ios(18.4)) API_UNAVAILABLE(tvos, watchos, visionos, macCatalyst);
/// Whether a number pad may float over the screen.
@property (nonatomic) BOOL allowsNumberPadPopover API_AVAILABLE(ios(26.0));
@end

NS_ASSUME_NONNULL_END
