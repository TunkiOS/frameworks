#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_name("suggestionHighlight"))) extern const NSAttributedStringKey _Nonnull CSSuggestionHighlightAttributeName API_AVAILABLE(macos(13.0), ios(16.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
enum __attribute__((enum_extensibility(open))) CSSuggestionKind : NSInteger;
typedef enum CSSuggestionKind CSSuggestionKind API_AVAILABLE(macos(13.0), ios(16.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);

enum __attribute__((swift_name("CSSuggestion.SuggestionKind"))) CSSuggestionKind : NSInteger {
    CSSuggestionKindNone,
    CSSuggestionKindCustom,
    CSSuggestionKindDefault
};

API_AVAILABLE(macos(13.0), ios(16.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSuggestion : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nonatomic, nonnull) NSAttributedString *localizedAttributedSuggestion __attribute__((swift_private));
@property (readonly, nonatomic) CSSuggestionKind suggestionKind;
- (NSComparisonResult)compareByRank:(nonnull CSSuggestion *)other;
- (NSComparisonResult)compare:(nonnull CSSuggestion *)other;
@end

#ifdef __cplusplus
}
#endif
