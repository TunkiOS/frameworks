#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The attribute of the part of a suggestion that the user has not typed.
__attribute__((swift_name("suggestionHighlight"))) extern const NSAttributedStringKey _Nonnull CSSuggestionHighlightAttributeName API_AVAILABLE(macos(13.0), ios(16.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
enum __attribute__((enum_extensibility(open))) CSSuggestionKind : NSInteger;
typedef enum CSSuggestionKind CSSuggestionKind API_AVAILABLE(macos(13.0), ios(16.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);

/// What a suggestion is.
enum __attribute__((swift_name("CSSuggestion.SuggestionKind"))) CSSuggestionKind : NSInteger {
    /// Nothing.
    CSSuggestionKindNone,
    /// One that the program made.
    CSSuggestionKindCustom,
    /// One that comes from the index.
    CSSuggestionKindDefault
};

/// Something that the user may want to search for.
API_AVAILABLE(macos(13.0), ios(16.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSuggestion : NSObject <NSSecureCoding, NSCopying>
/// The text, with the part that wasn't typed marked.
@property (readonly, nonatomic, nonnull) NSAttributedString *localizedAttributedSuggestion __attribute__((swift_private));
/// What it is.
@property (readonly, nonatomic) CSSuggestionKind suggestionKind;
/// Which of two suggestions fits better.
- (NSComparisonResult)compareByRank:(nonnull CSSuggestion *)other;
/// Which of two suggestions fits better. `compareByRank:` has taken its place.
- (NSComparisonResult)compare:(nonnull CSSuggestion *)other;
@end

#ifdef __cplusplus
}
#endif
