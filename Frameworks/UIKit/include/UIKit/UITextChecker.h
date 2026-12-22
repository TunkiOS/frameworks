#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Finds misspelled words in a string and offers corrections and completions, from the system's word list.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(3.2)) API_UNAVAILABLE(watchos)
@interface UITextChecker : NSObject
/// The first misspelled word in a range of a string at or after an offset, going on from the range's start when
/// `wrapFlag` is set; a location of NSNotFound when there is none or the language is not available.
- (NSRange)rangeOfMisspelledWordInString:(NSString *)stringToCheck range:(NSRange)range startingAt:(NSInteger)startingOffset wrap:(BOOL)wrapFlag language:(NSString *)language;
/// Known words close to the word in a range, or nil when the language is not available.
- (nullable NSArray<NSString *> *)guessesForWordRange:(NSRange)range inString:(NSString *)string language:(NSString *)language;
/// Known words that start with the partial word in a range, or nil when the language is not available.
- (nullable NSArray<NSString *> *)completionsForPartialWordRange:(NSRange)range inString:(NSString *)string language:(NSString *)language;
/// Stops counting a word as misspelled for this checker.
- (void)ignoreWord:(NSString *)wordToIgnore;
/// The words this checker ignores, nil until one is ignored.
@property (nonatomic, strong, nullable) NSArray<NSString *> *ignoredWords;
/// Adds a word to the words every checker knows.
+ (void)learnWord:(NSString *)word;
/// Whether a word has been learned.
+ (BOOL)hasLearnedWord:(NSString *)word;
/// Forgets a learned word.
+ (void)unlearnWord:(NSString *)word;
/// The languages words can be checked in.
@property (class, nonatomic, readonly) NSArray<NSString *> *availableLanguages;
/// Checks the grammar of a range; there is no grammar checker here, so the handler gets no results.
- (void)requestGrammarCheckingOfString:(NSString *)stringToCheck range:(NSRange)range waitForAllResults:(BOOL)waitForAllResults completionHandler:(void (^ _Nullable)(NSArray<NSTextCheckingResult *> *results))completionHandler API_AVAILABLE(ios(27.0), tvos(27.0), macos(27.0), visionos(27.0));
/// Stops reporting a grammar problem in a sentence.
- (void)ignoreGrammarRange:(NSRange)grammarRange inSentence:(NSString *)sentence API_AVAILABLE(ios(27.0), tvos(27.0), macos(27.0), visionos(27.0));
@end

NS_ASSUME_NONNULL_END
