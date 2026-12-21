#import <Foundation/Foundation.h>

@class NSView;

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
@end

NS_ASSUME_NONNULL_END
