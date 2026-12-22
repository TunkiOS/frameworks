#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

typedef NSString *NLTagScheme __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

extern const NLTagScheme NLTagSchemeTokenType API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTagScheme NLTagSchemeLexicalClass API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTagScheme NLTagSchemeNameType API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTagScheme NLTagSchemeNameTypeOrLexicalClass API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTagScheme NLTagSchemeLemma API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTagScheme NLTagSchemeLanguage API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTagScheme NLTagSchemeScript API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTagScheme NLTagSchemeSentimentScore API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
typedef NSString *NLTag __attribute__((swift_wrapper(struct)));
extern const NLTag NLTagWord API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagPunctuation API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagWhitespace API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagOther API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagNoun API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagVerb API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagAdjective API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagAdverb API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagPronoun API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagDeterminer API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagParticle API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagPreposition API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagNumber API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagConjunction API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagInterjection API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagClassifier API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagIdiom API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagOtherWord API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagSentenceTerminator API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagOpenQuote API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagCloseQuote API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagOpenParenthesis API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagCloseParenthesis API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagWordJoiner API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagDash API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagOtherPunctuation API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagParagraphBreak API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagOtherWhitespace API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagPersonalName API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagPlaceName API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern const NLTag NLTagOrganizationName API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));

#ifdef __cplusplus
}
#endif
