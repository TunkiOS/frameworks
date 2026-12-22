#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchQuery.h>
#import <CoreSpotlight/CSSuggestion.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CSUserInteraction : NSInteger;
typedef enum CSUserInteraction CSUserInteraction API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);

/// What the user did with a result.
enum __attribute__((swift_name("CSUserQuery.UserInteractionKind"))) CSUserInteraction : NSInteger {
    /// Opened it.
    CSUserInteractionSelect,
    /// The same as opening it.
    CSUserInteractionDefault = CSUserInteractionSelect,
    /// Looked at it for a while.
    CSUserInteractionFocus
};

/// How to search for what a user typed.
API_AVAILABLE(macos(13.0), ios(16.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSUserQueryContext : CSSearchQueryContext
/// Makes a context.
+ (nonnull CSUserQueryContext *)userQueryContext;
/// Makes a context for a suggestion that the user chose.
+ (nonnull CSUserQueryContext *)userQueryContextWithCurrentSuggestion:(CSSuggestion * _Nullable)currentSuggestion;
/// Whether the best results come first.
@property (assign, nonatomic) BOOL enableRankedResults;
/// Whether to look only for the words and not for what they mean.
@property (assign, nonatomic) BOOL disableSemanticSearch API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
/// How many items to find at most.
@property (assign, nonatomic) NSInteger maxResultCount;
/// How many suggestions to find at most.
@property (assign, nonatomic) NSInteger maxSuggestionCount;
/// How many of the items to put in order.
@property (assign, nonatomic) NSInteger maxRankedResultCount API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@end

/// A search for what a user typed.
API_AVAILABLE(macos(13.0), ios(16.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSUserQuery : CSSearchQuery
/// Gets the search ready, before the user types.
+ (void)prepare API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
/// Gets the search in some indexes ready, by how their files are protected.
+ (void)prepareProtectionClasses:(nonnull NSArray<NSFileProtectionType> *)protectionClasses API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
/// Makes a query for what was typed.
- (nonnull instancetype)initWithUserQueryString:(NSString * _Nullable)userQueryString userQueryContext:(CSUserQueryContext * _Nullable)userQueryContext __attribute__((objc_designated_initializer));
/// How many suggestions were found so far.
@property (readonly) NSInteger foundSuggestionCount;
/// Called with suggestions as they are found.
@property (copy, nullable) void (^foundSuggestionsHandler)(NSArray<CSSuggestion *> * _Nonnull);
/// Tells the index what the user did with an item, so that it finds better ones.
- (void)userEngagedWithItem:(nonnull CSSearchableItem *)item visibleItems:(nonnull NSArray<CSSearchableItem *> *)visibleItems userInteractionType:(CSUserInteraction)userInteractionType __attribute__((swift_private)) API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
/// Tells the index what the user did with a suggestion, so that it finds better ones.
- (void)userEngagedWithSuggestion:(nonnull CSSuggestion *)suggestion visibleSuggestions:(nonnull NSArray<CSSuggestion *> *)visibleSuggestions userInteractionType:(CSUserInteraction)userInteractionType __attribute__((swift_private)) API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
/// Starts the search.
- (void)start;
/// Ends the search.
- (void)cancel;
@end

#ifdef __cplusplus
}
#endif
