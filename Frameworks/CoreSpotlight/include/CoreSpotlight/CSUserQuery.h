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

enum __attribute__((swift_name("CSUserQuery.UserInteractionKind"))) CSUserInteraction : NSInteger {
    CSUserInteractionSelect,
    CSUserInteractionDefault = CSUserInteractionSelect,
    CSUserInteractionFocus
};

API_AVAILABLE(macos(13.0), ios(16.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSUserQueryContext : CSSearchQueryContext
+ (nonnull CSUserQueryContext *)userQueryContext;
+ (nonnull CSUserQueryContext *)userQueryContextWithCurrentSuggestion:(CSSuggestion * _Nullable)currentSuggestion;
@property (assign, nonatomic) BOOL enableRankedResults;
@property (assign, nonatomic) BOOL disableSemanticSearch API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@property (assign, nonatomic) NSInteger maxResultCount;
@property (assign, nonatomic) NSInteger maxSuggestionCount;
@property (assign, nonatomic) NSInteger maxRankedResultCount API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@end

API_AVAILABLE(macos(13.0), ios(16.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSUserQuery : CSSearchQuery
+ (void)prepare API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
+ (void)prepareProtectionClasses:(nonnull NSArray<NSFileProtectionType> *)protectionClasses API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)initWithUserQueryString:(NSString * _Nullable)userQueryString userQueryContext:(CSUserQueryContext * _Nullable)userQueryContext __attribute__((objc_designated_initializer));
@property (readonly) NSInteger foundSuggestionCount;
@property (copy, nullable) void (^foundSuggestionsHandler)(NSArray<CSSuggestion *> * _Nonnull);
- (void)userEngagedWithItem:(nonnull CSSearchableItem *)item visibleItems:(nonnull NSArray<CSSearchableItem *> *)visibleItems userInteractionType:(CSUserInteraction)userInteractionType __attribute__((swift_private)) API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
- (void)userEngagedWithSuggestion:(nonnull CSSuggestion *)suggestion visibleSuggestions:(nonnull NSArray<CSSuggestion *> *)visibleSuggestions userInteractionType:(CSUserInteraction)userInteractionType __attribute__((swift_private)) API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
- (void)start;
- (void)cancel;
@end

#ifdef __cplusplus
}
#endif
