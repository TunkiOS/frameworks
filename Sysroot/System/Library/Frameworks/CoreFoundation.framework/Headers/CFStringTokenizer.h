/* Words, sentences, paragraphs and lines of a text, by its language's rules.
 * See "CFStringTokenizer" in Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_STRINGTOKENIZER_H
#define _SYSROOT_CF_STRINGTOKENIZER_H

#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFLocale.h>
#include <CoreFoundation/CFString.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

/* The language that a text is most likely in, as BCP 47 names it. */
CF_EXPORT CFStringRef CFStringTokenizerCopyBestStringLanguage(CFStringRef string, CFRange range);

struct CF_BRIDGED_MUTABLE_TYPE(id) __CFStringTokenizer;
typedef struct __CFStringTokenizer *CFStringTokenizerRef;

/* Options: one unit to divide into, and what to find out about each. */
CF_ENUM(CFOptionFlags) {
    kCFStringTokenizerUnitWord = 0,
    kCFStringTokenizerUnitSentence = 1,
    kCFStringTokenizerUnitParagraph = 2,
    kCFStringTokenizerUnitLineBreak = 3,
    /* As words, with what is between them as tokens too. */
    kCFStringTokenizerUnitWordBoundary = 4,

    kCFStringTokenizerAttributeLatinTranscription = 1UL << 16,
    kCFStringTokenizerAttributeLanguage = 1UL << 17
};

/* What a token is: none (0, at the end), and what it has in it. */
typedef CF_OPTIONS(CFOptionFlags, CFStringTokenizerTokenType) {
    kCFStringTokenizerTokenNone = 0,
    kCFStringTokenizerTokenNormal = 1UL << 0,
    kCFStringTokenizerTokenHasSubTokensMask = 1UL << 1,
    kCFStringTokenizerTokenHasDerivedSubTokensMask = 1UL << 2,
    kCFStringTokenizerTokenHasHasNumbersMask = 1UL << 3,
    kCFStringTokenizerTokenHasNonLettersMask = 1UL << 4,
    kCFStringTokenizerTokenIsCJWordMask = 1UL << 5
};

CF_EXPORT CFTypeID CFStringTokenizerGetTypeID(void);
CF_EXPORT CFStringTokenizerRef CFStringTokenizerCreate(CFAllocatorRef allocator, CFStringRef string, CFRange range,
                                                       CFOptionFlags options, CFLocaleRef locale);
CF_EXPORT void CFStringTokenizerSetString(CFStringTokenizerRef tokenizer, CFStringRef string, CFRange range);

/* Going to the token at a character, and to the next. */
CF_EXPORT CFStringTokenizerTokenType CFStringTokenizerGoToTokenAtIndex(CFStringTokenizerRef tokenizer,
                                                                       CFIndex index);
CF_EXPORT CFStringTokenizerTokenType CFStringTokenizerAdvanceToNextToken(CFStringTokenizerRef tokenizer);

/* The token it is at: where, an attribute, and the parts of a compound (as
 * ranges, or as strings where the parts are not in the text). */
CF_EXPORT CFRange CFStringTokenizerGetCurrentTokenRange(CFStringTokenizerRef tokenizer);
CF_EXPORT CFTypeRef CFStringTokenizerCopyCurrentTokenAttribute(CFStringTokenizerRef tokenizer,
                                                               CFOptionFlags attribute);
CF_EXPORT CFIndex CFStringTokenizerGetCurrentSubTokens(CFStringTokenizerRef tokenizer, CFRange *ranges,
                                                       CFIndex capacity, CFMutableArrayRef derived);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
