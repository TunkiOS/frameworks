/* The words of a text, and what each is: its language, its part of speech, a
 * name. See NSLinguisticTagger in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_LINGUISTICTAGGER_H
#define _SYSROOT_NS_LINGUISTICTAGGER_H

#include <Foundation/NSObject.h>
#include <Foundation/NSString.h>

@class NSArray<ObjectType>, NSOrthography, NSValue;

NS_ASSUME_NONNULL_BEGIN

/* What is asked of each word. */
typedef NSString *NSLinguisticTagScheme NS_TYPED_EXTENSIBLE_ENUM;
FOUNDATION_EXPORT const NSLinguisticTagScheme NSLinguisticTagSchemeTokenType;
FOUNDATION_EXPORT const NSLinguisticTagScheme NSLinguisticTagSchemeLexicalClass;
FOUNDATION_EXPORT const NSLinguisticTagScheme NSLinguisticTagSchemeNameType;
FOUNDATION_EXPORT const NSLinguisticTagScheme NSLinguisticTagSchemeNameTypeOrLexicalClass;
FOUNDATION_EXPORT const NSLinguisticTagScheme NSLinguisticTagSchemeLemma;
FOUNDATION_EXPORT const NSLinguisticTagScheme NSLinguisticTagSchemeLanguage;
FOUNDATION_EXPORT const NSLinguisticTagScheme NSLinguisticTagSchemeScript;

/* The answers: for the kind of token, */
typedef NSString *NSLinguisticTag NS_TYPED_EXTENSIBLE_ENUM;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagWord;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagPunctuation;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagWhitespace;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagOther;
/* for the part of speech, */
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagNoun;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagVerb;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagAdjective;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagAdverb;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagPronoun;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagDeterminer;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagParticle;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagPreposition;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagNumber;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagConjunction;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagInterjection;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagClassifier;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagIdiom;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagOtherWord;
/* the kind of mark or space, */
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagSentenceTerminator;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagOpenQuote;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagCloseQuote;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagOpenParenthesis;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagCloseParenthesis;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagWordJoiner;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagDash;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagOtherPunctuation;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagParagraphBreak;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagOtherWhitespace;
/* and what the name names. */
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagPersonalName;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagPlaceName;
FOUNDATION_EXPORT const NSLinguisticTag NSLinguisticTagOrganizationName;

/* The pieces that are tagged. */
typedef NS_ENUM(NSInteger, NSLinguisticTaggerUnit) {
    NSLinguisticTaggerUnitWord = 0,
    NSLinguisticTaggerUnitSentence = 1,
    NSLinguisticTaggerUnitParagraph = 2,
    NSLinguisticTaggerUnitDocument = 3
};

/* Which are passed over; and a name of several words as one. */
typedef NS_OPTIONS(NSUInteger, NSLinguisticTaggerOptions) {
    NSLinguisticTaggerOmitWords = 1UL << 0,
    NSLinguisticTaggerOmitPunctuation = 1UL << 1,
    NSLinguisticTaggerOmitWhitespace = 1UL << 2,
    NSLinguisticTaggerOmitOther = 1UL << 3,
    NSLinguisticTaggerJoinNames = 1UL << 4
} NS_SWIFT_NAME(NSLinguisticTagger.Options);

FOUNDATION_EXPORT
@interface NSLinguisticTagger : NSObject

- (instancetype)initWithTagSchemes:(NSArray<NSLinguisticTagScheme> *)schemes options:(NSUInteger)options NS_DESIGNATED_INITIALIZER;
@property (readonly, copy) NSArray<NSLinguisticTagScheme> *tagSchemes;
+ (NSArray<NSLinguisticTagScheme> *)availableTagSchemesForLanguage:(NSString *)language;
+ (NSArray<NSLinguisticTagScheme> *)availableTagSchemesForUnit:(NSLinguisticTaggerUnit)unit language:(NSString *)language;

/* The text. The tagger is told if it is edited in place. */
@property (nullable, retain) NSString *string;
- (void)stringEditedInRange:(NSRange)range changeInLength:(NSInteger)change;
- (void)setOrthography:(nullable NSOrthography *)orthography range:(NSRange)range;
- (nullable NSOrthography *)orthographyAtIndex:(NSUInteger)index effectiveRange:(nullable NSRangePointer)range;
@property (nullable, readonly, copy) NSString *dominantLanguage;
+ (nullable NSString *)dominantLanguageForString:(NSString *)string;

- (NSRange)tokenRangeAtIndex:(NSUInteger)index unit:(NSLinguisticTaggerUnit)unit;
- (NSRange)sentenceRangeForRange:(NSRange)range;

/* The tags: one after another, all, or one. */
- (void)enumerateTagsInRange:(NSRange)range
                        unit:(NSLinguisticTaggerUnit)unit
                      scheme:(NSLinguisticTagScheme)scheme
                     options:(NSLinguisticTaggerOptions)options
                  usingBlock:(void (NS_NOESCAPE ^)(NSLinguisticTag _Nullable tag, NSRange token, BOOL *stop))block;
- (void)enumerateTagsInRange:(NSRange)range
                      scheme:(NSLinguisticTagScheme)scheme
                     options:(NSLinguisticTaggerOptions)options
                  usingBlock:(void (NS_NOESCAPE ^)(NSLinguisticTag _Nullable tag, NSRange token, NSRange sentence, BOOL *stop))block;
- (NSArray<NSLinguisticTag> *)tagsInRange:(NSRange)range
                                     unit:(NSLinguisticTaggerUnit)unit
                                   scheme:(NSLinguisticTagScheme)scheme
                                  options:(NSLinguisticTaggerOptions)options
                              tokenRanges:(NSArray<NSValue *> *_Nullable *_Nullable)tokens;
- (NSArray<NSString *> *)tagsInRange:(NSRange)range
                              scheme:(NSString *)scheme
                             options:(NSLinguisticTaggerOptions)options
                         tokenRanges:(NSArray<NSValue *> *_Nullable *_Nullable)tokens;
- (nullable NSLinguisticTag)tagAtIndex:(NSUInteger)index
                                  unit:(NSLinguisticTaggerUnit)unit
                                scheme:(NSLinguisticTagScheme)scheme
                            tokenRange:(nullable NSRangePointer)token;
- (nullable NSLinguisticTag)tagAtIndex:(NSUInteger)index
                                scheme:(NSLinguisticTagScheme)scheme
                            tokenRange:(nullable NSRangePointer)token
                         sentenceRange:(nullable NSRangePointer)sentence;
/* All that it may be, the likeliest first. */
- (nullable NSArray<NSString *> *)possibleTagsAtIndex:(NSUInteger)index
                                               scheme:(NSString *)scheme
                                           tokenRange:(nullable NSRangePointer)token
                                        sentenceRange:(nullable NSRangePointer)sentence
                                               scores:(NSArray<NSValue *> *_Nullable *_Nullable)scores;

@end

NS_ASSUME_NONNULL_END

#endif
