#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSView;
@class NSPanel;
@class NSMenu;
@class NSViewController;
@protocol NSTextInputClient;

NS_ASSUME_NONNULL_BEGIN

/// Checks the spelling of text against a list of words, keeping the words
/// to ignore for each document by its tag, and the words learned.
NS_SWIFT_UI_ACTOR
@interface NSSpellChecker : NSObject
/// The checker every caller shares, made when first asked for.
@property (class, readonly, strong) NSSpellChecker *sharedSpellChecker;
/// Whether the shared checker has been made.
@property (class, readonly) BOOL sharedSpellCheckerExists;
/// A tag for a new document, different from every tag given before.
+ (NSInteger)uniqueSpellDocumentTag;
/// The range of the first misspelled word after the offset, wrapping to the start if asked; the number of words looked at goes in wordCount.
- (NSRange)checkSpellingOfString:(NSString *)stringToCheck startingAt:(NSInteger)startingOffset language:(nullable NSString *)language wrap:(BOOL)wrapFlag inSpellDocumentWithTag:(NSInteger)tag wordCount:(nullable NSInteger *)wordCount;
/// The range of the first misspelled word after the offset.
- (NSRange)checkSpellingOfString:(NSString *)stringToCheck startingAt:(NSInteger)startingOffset;
/// The number of words in the string, or -1 for none.
- (NSInteger)countWordsInString:(NSString *)stringToCount language:(nullable NSString *)language;
/// Words spelled like this one are not misspelled in the document from now on.
- (void)ignoreWord:(NSString *)wordToIgnore inSpellDocumentWithTag:(NSInteger)tag;
/// The words ignored in the document, or nil if none.
- (nullable NSArray<NSString *> *)ignoredWordsInSpellDocumentWithTag:(NSInteger)tag;
/// Replaces the words ignored in the document.
- (void)setIgnoredWords:(NSArray<NSString *> *)words inSpellDocumentWithTag:(NSInteger)tag;
/// Known words close to a word, best first; nil for an empty range.
- (nullable NSArray<NSString *> *)guessesForWordRange:(NSRange)range inString:(NSString *)string language:(nullable NSString *)language inSpellDocumentWithTag:(NSInteger)tag;
/// The first guess for a misspelled word, or nil.
- (nullable NSString *)correctionForWordRange:(NSRange)range inString:(NSString *)string language:(NSString *)language inSpellDocumentWithTag:(NSInteger)tag;
/// Known words that start with a partial word.
- (nullable NSArray<NSString *> *)completionsForPartialWordRange:(NSRange)range inString:(NSString *)string language:(nullable NSString *)language inSpellDocumentWithTag:(NSInteger)tag;
/// Forgets the document's ignored words.
- (void)closeSpellDocumentWithTag:(NSInteger)tag;
/// Takes away the correction indicator; there is none shown.
- (void)dismissCorrectionIndicatorForView:(NSView *)view;
/// Shows the word in the spelling panel; there is no panel.
- (void)updateSpellingPanelWithMisspelledWord:(NSString *)word;
/// The languages that can be checked.
@property (readonly, copy) NSArray<NSString *> *availableLanguages;
/// The languages the user prefers, of those that can be checked.
@property (readonly, copy) NSArray<NSString *> *userPreferredLanguages;
/// Whether the language of text is found by itself.
@property BOOL automaticallyIdentifiesLanguages;
/// Adds a word to the known words.
- (void)learnWord:(NSString *)word;
/// Whether the word was learned.
- (BOOL)hasLearnedWord:(NSString *)word;
/// Removes a learned word.
- (void)unlearnWord:(NSString *)word;
/// The language checked.
- (NSString *)language;
/// Checks a language from now on, if it can be checked.
- (BOOL)setLanguage:(NSString *)language;
/// The spelling panel: made when first asked for and never shown, as there are no panel controls here.
@property (readonly, strong) NSPanel *spellingPanel;
/// The substitutions panel: made when first asked for and never shown.
@property (readonly, strong) NSPanel *substitutionsPanel;
/// Shows a correction for typed text; no indicator is shown here, so the handler is not called.
- (void)showCorrectionIndicatorOfType:(NSCorrectionIndicatorType)type primaryString:(NSString *)primaryString alternativeStrings:(NSArray<NSString *> *)alternativeStrings forStringInRect:(NSRect)rectOfTypedString view:(NSView *)view completionHandler:(void (^ _Nullable)(NSString * _Null_unspecified acceptedString))completionBlock;
/// The user's setting NSAutomaticTextReplacementEnabled.
@property (class, readonly, getter=isAutomaticTextReplacementEnabled) BOOL automaticTextReplacementEnabled;
/// The user's setting NSAutomaticSpellingCorrectionEnabled.
@property (class, readonly, getter=isAutomaticSpellingCorrectionEnabled) BOOL automaticSpellingCorrectionEnabled;
/// The user's setting NSAutomaticQuoteSubstitutionEnabled.
@property (class, readonly, getter=isAutomaticQuoteSubstitutionEnabled) BOOL automaticQuoteSubstitutionEnabled;
/// The user's setting NSAutomaticDashSubstitutionEnabled.
@property (class, readonly, getter=isAutomaticDashSubstitutionEnabled) BOOL automaticDashSubstitutionEnabled;
/// Finds the next sentence with a grammar problem; there is no grammar checking here, so none is found and there are no details.
- (NSRange)checkGrammarOfString:(NSString *)stringToCheck startingAt:(NSInteger)startingOffset language:(nullable NSString *)language wrap:(BOOL)wrapFlag inSpellDocumentWithTag:(NSInteger)tag details:(NSArray<NSDictionary<NSString *, id> *> * _Nullable * _Nullable)details API_AVAILABLE(macos(10.5));
/// Checks the range: a result for each misspelled word when spelling is asked for, and one for the whole range when the orthography is.
- (NSArray<NSTextCheckingResult *> *)checkString:(NSString *)stringToCheck range:(NSRange)range types:(NSTextCheckingTypes)checkingTypes options:(nullable NSDictionary<NSTextCheckingOptionKey, id> *)options inSpellDocumentWithTag:(NSInteger)tag orthography:(NSOrthography * _Nullable * _Nullable)orthography wordCount:(nullable NSInteger *)wordCount API_AVAILABLE(macos(10.6)) NS_SWIFT_NAME(check(_:range:types:options:inSpellDocumentWithTag:orthography:wordCount:));
/// Checks the range as checkString: does, later and on another thread, and gives the request's number at once.
- (NSInteger)requestCheckingOfString:(NSString *)stringToCheck range:(NSRange)range types:(NSTextCheckingTypes)checkingTypes options:(nullable NSDictionary<NSTextCheckingOptionKey, id> *)options inSpellDocumentWithTag:(NSInteger)tag completionHandler:(void (^ _Nullable)(NSInteger sequenceNumber, NSArray<NSTextCheckingResult *> *results, NSOrthography *orthography, NSInteger wordCount))completionHandler API_AVAILABLE(macos(10.6));
/// Offers the guesses for the word before the selection as corrections, later and on another thread, and gives the request's number at once.
- (NSInteger)requestCandidatesForSelectedRange:(NSRange)selectedRange inString:(NSString *)stringToCheck types:(NSTextCheckingTypes)checkingTypes options:(nullable NSDictionary<NSTextCheckingOptionKey, id> *)options inSpellDocumentWithTag:(NSInteger)tag completionHandler:(void (^ _Nullable)(NSInteger sequenceNumber, NSArray<NSTextCheckingResult *> *candidates))completionHandler API_AVAILABLE(macos(10.12.2));
/// A menu for a result; there are no correction menus here.
- (nullable NSMenu *)menuForResult:(NSTextCheckingResult *)result string:(NSString *)checkedString options:(nullable NSDictionary<NSTextCheckingOptionKey, id> *)options atLocation:(NSPoint)location inView:(NSView *)view API_AVAILABLE(macos(10.6));
/// The curly double and single quotes, opening then closing.
- (NSArray<NSString *> *)userQuotesArrayForLanguage:(NSString *)language API_AVAILABLE(macos(10.6));
/// The user's text replacements; none here.
@property (readonly, copy) NSDictionary<NSString *, NSString *> *userReplacementsDictionary API_AVAILABLE(macos(10.6));
/// Shows a grammar problem in the spelling panel; the panel has no controls here.
- (void)updateSpellingPanelWithGrammarString:(NSString *)string detail:(NSDictionary<NSString *, id> *)detail API_AVAILABLE(macos(10.5));
/// A view added to the spelling panel; none until set.
@property (nullable, strong) NSView *accessoryView;
/// A view controller added to the substitutions panel; none until set.
@property (nullable, strong) NSViewController *substitutionsPanelAccessoryViewController API_AVAILABLE(macos(10.6));
/// Brings the panels up to date with the settings.
- (void)updatePanels API_AVAILABLE(macos(10.6));
/// Ignores a grammar problem; there is no grammar checking here.
- (void)ignoreGrammarRange:(NSRange)grammarRange inSentence:(NSString *)sentence inSpellDocumentWithTag:(NSInteger)tag API_AVAILABLE(macos(27.0));
/// The language of the word; none is told apart here.
- (nullable NSString *)languageForWordRange:(NSRange)range inString:(NSString *)string orthography:(nullable NSOrthography *)orthography API_AVAILABLE(macos(10.7));
/// Takes note of how the user answered a correction; nothing is learned from it here.
- (void)recordResponse:(NSCorrectionResponse)response toCorrection:(NSString *)correction forWord:(NSString *)word language:(nullable NSString *)language inSpellDocumentWithTag:(NSInteger)tag API_AVAILABLE(macos(10.7));
/// Shows a prediction in the client; there are no predictions here.
- (void)showInlinePredictionForCandidates:(NSArray<NSTextCheckingResult *> *)candidates client:(id <NSTextInputClient>)client API_AVAILABLE(macos(14.0));
/// Whether a correction must not be made before the string; never here.
- (BOOL)preventsAutocorrectionBeforeString:(NSString *)string language:(nullable NSString *)language API_AVAILABLE(macos(10.12)) NS_SWIFT_NAME(preventsAutocorrection(before:language:));
/// Whether a space put in automatically goes when the following string starts with punctuation.
- (BOOL)deletesAutospaceBetweenString:(NSString *)precedingString andString:(NSString *)followingString language:(nullable NSString *)language API_AVAILABLE(macos(10.12.2));
/// Sets the word shown in the spelling panel.
- (void)setWordFieldStringValue:(NSString *)string;
/// The user's setting NSAutomaticCapitalizationEnabled, on when not set.
@property (class, readonly, getter=isAutomaticCapitalizationEnabled) BOOL automaticCapitalizationEnabled API_AVAILABLE(macos(10.12));
/// The user's setting NSAutomaticPeriodSubstitutionEnabled, on when not set.
@property (class, readonly, getter=isAutomaticPeriodSubstitutionEnabled) BOOL automaticPeriodSubstitutionEnabled API_AVAILABLE(macos(10.12));
/// The user's setting NSAutomaticTextCompletionEnabled, on when not set.
@property (class, readonly, getter=isAutomaticTextCompletionEnabled) BOOL automaticTextCompletionEnabled API_AVAILABLE(macos(10.12.2));
/// The user's setting NSAutomaticInlinePredictionEnabled, on when not set.
@property (class, readonly, getter=isAutomaticInlinePredictionEnabled) BOOL automaticInlinePredictionEnabled API_AVAILABLE(macos(14.0));
@end

/// Members the SDK deprecated before Swift could call them; written in Objective-C.
@interface NSSpellChecker (NSDeprecated)
/// The guesses for the whole word.
- (null_unspecified NSArray *)guessesForWord:(null_unspecified NSString *)word API_DEPRECATED("Use -guessesForWordRange:inString:language:inSpellDocumentWithTag instead", macos(10.0,10.6));
/// Forgets a learned word.
- (void)forgetWord:(null_unspecified NSString *)word API_DEPRECATED_WITH_REPLACEMENT("unlearnWord:", macos(10.0,10.5));
@end

NS_ASSUME_NONNULL_END
