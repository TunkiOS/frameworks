#import "Bridge.h"

// Members newer than the oldest system this builds for are here on all of them.
#pragma clang diagnostic ignored "-Wunguarded-availability-new"

@implementation CSSearchQueryContext

- (instancetype)init {
    if ((self = [super init])) _fetchAttributes = @[];
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    CSSearchQueryContext *copy = [[self.class allocWithZone:zone] init];
    copy.fetchAttributes = [_fetchAttributes copy];
    copy.filterQueries = _filterQueries;
    copy.keyboardLanguage = _keyboardLanguage;
#if TARGET_OS_OSX
    copy.sourceOptions = _sourceOptions;
#endif
    return copy;
}

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_fetchAttributes forKey:@"fetchAttributes"];
    [coder encodeObject:_filterQueries forKey:@"filterQueries"];
    [coder encodeObject:_keyboardLanguage forKey:@"keyboardLanguage"];
#if TARGET_OS_OSX
    [coder encodeInteger:(NSInteger)_sourceOptions forKey:@"sourceOptions"];
#endif
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self init])) return nil;
    NSSet *strings = [NSSet setWithObjects:NSArray.class, NSString.class, nil];
    _fetchAttributes = [coder decodeObjectOfClasses:strings forKey:@"fetchAttributes"] ?: @[];
    _filterQueries = [coder decodeObjectOfClasses:strings forKey:@"filterQueries"];
    _keyboardLanguage = [coder decodeObjectOfClass:NSString.class forKey:@"keyboardLanguage"];
#if TARGET_OS_OSX
    _sourceOptions = (CSSearchQuerySourceOptions)[coder decodeIntegerForKey:@"sourceOptions"];
#endif
    return self;
}
@end

@implementation CSUserQueryContext

- (instancetype)init {
    // QUIRK: the other numbers are 0, for no limit. Observed on macOS 27.0; the test is "queries" in Tests/main.swift.
    if ((self = [super init])) _maxRankedResultCount = 100;
    return self;
}

+ (CSUserQueryContext *)userQueryContext { return [self new]; }
/// There are no suggestions to go on from.
+ (CSUserQueryContext *)userQueryContextWithCurrentSuggestion:(CSSuggestion *)currentSuggestion { return [self new]; }

- (id)copyWithZone:(NSZone *)zone {
    CSUserQueryContext *copy = [super copyWithZone:zone];
    copy.enableRankedResults = _enableRankedResults;
    copy.disableSemanticSearch = _disableSemanticSearch;
    copy.maxResultCount = _maxResultCount;
    copy.maxSuggestionCount = _maxSuggestionCount;
    copy.maxRankedResultCount = _maxRankedResultCount;
    return copy;
}

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeBool:_enableRankedResults forKey:@"enableRankedResults"];
    [coder encodeBool:_disableSemanticSearch forKey:@"disableSemanticSearch"];
    [coder encodeInteger:_maxResultCount forKey:@"maxResultCount"];
    [coder encodeInteger:_maxSuggestionCount forKey:@"maxSuggestionCount"];
    [coder encodeInteger:_maxRankedResultCount forKey:@"maxRankedResultCount"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [super initWithCoder:coder])) return nil;
    _enableRankedResults = [coder decodeBoolForKey:@"enableRankedResults"];
    _disableSemanticSearch = [coder decodeBoolForKey:@"disableSemanticSearch"];
    _maxResultCount = [coder decodeIntegerForKey:@"maxResultCount"];
    _maxSuggestionCount = [coder decodeIntegerForKey:@"maxSuggestionCount"];
    _maxRankedResultCount = [coder decodeIntegerForKey:@"maxRankedResultCount"];
    return self;
}
@end

@implementation CSSearchQuery {
    NSString *_queryString;
    CSSearchQueryContext *_context;
    BOOL _isStarted, _cancelled;
    NSUInteger _foundItemCount;
}

- (instancetype)initWithQueryString:(NSString *)queryString queryContext:(CSSearchQueryContext *)queryContext {
    if ((self = [super init])) {
        _queryString = [queryString copy];
        _context = [queryContext copy] ?: [CSSearchQueryContext new];
        _protectionClasses = @[];
    }
    return self;
}

- (instancetype)initWithQueryString:(NSString *)queryString attributes:(NSArray<NSString *> *)attributes {
    CSSearchQueryContext *context = [CSSearchQueryContext new];
    context.fetchAttributes = attributes ?: @[];
    return [self initWithQueryString:queryString queryContext:context];
}

/// The items, or nil if this isn't a query.
- (NSArray<CSSearchableItem *> *)findIn:(CSSearchQueryContext *)context { return CSFindItems(_queryString ?: @"", context.filterQueries ?: @[]); }

- (void)start {
    @synchronized(self) {
        // It searches once.
        if (_isStarted || _cancelled) return;
        _isStarted = YES;
    }
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{ [self run]; });
}

- (void)run {
    NSArray<CSSearchableItem *> *items = [self findIn:_context];
    NSInteger code = items ? 0 : CSSearchQueryErrorCodeInvalidQuery;
    // Items come with the attributes that were asked for.
    for (CSSearchableItem *item in items) item.attributeSet = [item.attributeSet setWithAttributes:_context.fetchAttributes];
    if (items.count && !self.cancelled) {
        @synchronized(self) { _foundItemCount = items.count; }
        void (^found)(NSArray<CSSearchableItem *> *) = self.foundItemsHandler;
        if (found) found(items);
    }
    if (self.cancelled) code = CSSearchQueryErrorCodeCancelled;
    void (^completion)(NSError *) = self.completionHandler;
    if (completion) completion(code ? [NSError errorWithDomain:CSSearchQueryErrorDomain code:code userInfo:nil] : nil);
}

- (void)cancel { @synchronized(self) { _cancelled = YES; } }
- (BOOL)isCancelled { @synchronized(self) { return _cancelled; } }
- (NSUInteger)foundItemCount { @synchronized(self) { return _foundItemCount; } }
@end

@implementation CSUserQuery {
    NSString *_text;
}

// Nothing has to be made ready.
+ (void)prepare {}
+ (void)prepareProtectionClasses:(NSArray<NSFileProtectionType> *)protectionClasses {}

- (instancetype)initWithUserQueryString:(NSString *)userQueryString userQueryContext:(CSUserQueryContext *)userQueryContext {
    if ((self = [super initWithQueryString:userQueryString ?: @"" queryContext:userQueryContext ?: CSUserQueryContext.userQueryContext])) _text = [userQueryString copy];
    return self;
}

- (instancetype)initWithQueryString:(NSString *)queryString queryContext:(CSSearchQueryContext *)queryContext {
    return [self initWithUserQueryString:queryString
                        userQueryContext:[queryContext isKindOfClass:CSUserQueryContext.class] ? (CSUserQueryContext *)queryContext : nil];
}

- (NSArray<CSSearchableItem *> *)findIn:(CSSearchQueryContext *)context {
    CSUserQueryContext *own = [context isKindOfClass:CSUserQueryContext.class] ? (CSUserQueryContext *)context : CSUserQueryContext.userQueryContext;
    NSArray *items = CSFindItemsForUser(_text ?: @"", own.filterQueries ?: @[], own.enableRankedResults);
    NSUInteger limit = own.maxResultCount > 0 ? (NSUInteger)own.maxResultCount : NSUIntegerMax;
    if (own.enableRankedResults && own.maxRankedResultCount > 0) limit = MIN(limit, (NSUInteger)own.maxRankedResultCount);
    return items.count > limit ? [items subarrayWithRange:NSMakeRange(0, limit)] : items;
}

/// Nothing makes suggestions.
- (NSInteger)foundSuggestionCount { return 0; }

// Nothing learns from what is chosen.
- (void)userEngagedWithItem:(CSSearchableItem *)item visibleItems:(NSArray<CSSearchableItem *> *)visibleItems
        userInteractionType:(CSUserInteraction)userInteractionType {}
- (void)userEngagedWithSuggestion:(CSSuggestion *)suggestion visibleSuggestions:(NSArray<CSSuggestion *> *)visibleSuggestions
              userInteractionType:(CSUserInteraction)userInteractionType {}

- (void)start { [super start]; }
- (void)cancel { [super cancel]; }
@end

@implementation CSSuggestion

- (instancetype)init {
    if ((self = [super init])) _localizedAttributedSuggestion = [NSAttributedString new];
    return self;
}

- (NSComparisonResult)compareByRank:(CSSuggestion *)other { return NSOrderedSame; }
- (NSComparisonResult)compare:(CSSuggestion *)other {
    return [_localizedAttributedSuggestion.string localizedStandardCompare:other.localizedAttributedSuggestion.string];
}
- (id)copyWithZone:(NSZone *)zone { return self; }

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_localizedAttributedSuggestion forKey:@"suggestion"];
    [coder encodeInteger:_suggestionKind forKey:@"kind"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self init])) return nil;
    _localizedAttributedSuggestion = [coder decodeObjectOfClass:NSAttributedString.class forKey:@"suggestion"] ?: [NSAttributedString new];
    _suggestionKind = [coder decodeIntegerForKey:@"kind"];
    return self;
}
@end
