#import <CoreSpotlight/CoreSpotlight.h>

// The functions of Bridge.swift, and what the classes give each other.

#define HIDDEN __attribute__((visibility("hidden")))

/// An index of that name, or the default one, which has no batches, for nil. Indexes of a name share their items.
extern HIDDEN NSObject *CSOpenIndex(NSString *name) NS_RETURNS_RETAINED;
extern HIDDEN void CSIndexItems(NSObject *index, NSArray<CSSearchableItem *> *items);
extern HIDDEN void CSDeleteItems(NSObject *index, NSArray<NSString *> *identifiers);
extern HIDDEN void CSDeleteDomains(NSObject *index, NSArray<NSString *> *domains);
extern HIDDEN void CSDeleteAll(NSObject *index);
extern HIDDEN void CSBeginBatch(NSObject *index);
/// Answers with a code of CSIndexErrorDomain, or 0. The expected state counts if `checks` is set.
extern HIDDEN NSInteger CSEndBatch(NSObject *index, BOOL checks, NSData *expected, NSData *state);
extern HIDDEN NSData *CSClientState(NSObject *index) NS_RETURNS_RETAINED;

/// The items of all indexes that a query and all the filters find, or nil if one of them isn't a query.
extern HIDDEN NSArray<CSSearchableItem *> *CSFindItems(NSString *query, NSArray<NSString *> *filters) NS_RETURNS_RETAINED;
/// The items that match what a person typed. If they are ranked, the best are first and have their ranks.
extern HIDDEN NSArray<CSSearchableItem *> *CSFindItemsForUser(NSString *text, NSArray<NSString *> *filters, BOOL isRanked) NS_RETURNS_RETAINED;

extern HIDDEN BOOL CSIsValidKeyName(NSString *name);
extern HIDDEN NSDate *CSDefaultExpiration(void) NS_RETURNS_RETAINED;

@interface CSSearchableItemAttributeSet (Internal)
/// The attributes by their names, with those of custom keys.
@property (readonly) NSDictionary<NSString *, id> *allAttributes;
/// Changes the attributes that the other set was given, also to nil.
- (void)updateFrom:(CSSearchableItemAttributeSet *)other;
/// Another set, with only the attributes of these names.
- (CSSearchableItemAttributeSet *)setWithAttributes:(NSArray<NSString *> *)names;
@end

@interface CSSearchableItem (Internal)
/// How well a user's query found it. Less is better.
@property NSInteger rank;
@end
