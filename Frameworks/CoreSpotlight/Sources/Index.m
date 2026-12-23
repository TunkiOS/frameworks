#import "Bridge.h"

// Members newer than the oldest system this builds for are here on all of them.
#pragma clang diagnostic ignored "-Wunguarded-availability-new"

@implementation CSSearchableItem {
    NSDate *_expirationDate;
    CSSearchableItemAttributeSet *_attributeSet;
    NSInteger _rank;
}

- (instancetype)init { return [self initWithUniqueIdentifier:nil domainIdentifier:nil attributeSet:[CSSearchableItemAttributeSet new]]; }

- (instancetype)initWithUniqueIdentifier:(NSString *)uniqueIdentifier domainIdentifier:(NSString *)domainIdentifier
                            attributeSet:(CSSearchableItemAttributeSet *)attributeSet {
    if ((self = [super init])) {
        _uniqueIdentifier = [uniqueIdentifier copy] ?: NSUUID.UUID.UUIDString;
        _attributeSet = attributeSet;
        _expirationDate = CSDefaultExpiration();
        if (domainIdentifier) attributeSet.domainIdentifier = domainIdentifier;
    }
    return self;
}

- (CSSearchableItemAttributeSet *)attributeSet { @synchronized(self) { return _attributeSet; } }
- (void)setAttributeSet:(CSSearchableItemAttributeSet *)value { @synchronized(self) { _attributeSet = value; } }

/// QUIRK: the domain is the attribute set's: a change of either is one of both. Observed on macOS 27.0; the test is "items" in
/// Tests/main.swift.
- (NSString *)domainIdentifier { return self.attributeSet.domainIdentifier; }
- (void)setDomainIdentifier:(NSString *)value { self.attributeSet.domainIdentifier = value; }

- (NSDate *)expirationDate { @synchronized(self) { return _expirationDate; } }
- (void)setExpirationDate:(NSDate *)value { @synchronized(self) { _expirationDate = [value copy] ?: CSDefaultExpiration(); } }

- (NSInteger)rank { return _rank; }
- (void)setRank:(NSInteger)value { _rank = value; }
- (NSComparisonResult)compareByRank:(CSSearchableItem *)other { return [@(_rank) compare:@(other.rank)]; }

- (void)updateFrom:(CSSearchableItem *)other {
    [self.attributeSet updateFrom:other.attributeSet];
    self.expirationDate = other.expirationDate;
}

- (id)copyWithZone:(NSZone *)zone {
    CSSearchableItem *copy = [[self.class allocWithZone:zone] initWithUniqueIdentifier:self.uniqueIdentifier domainIdentifier:nil attributeSet:[self.attributeSet copy]];
    copy.expirationDate = self.expirationDate;
    copy.isUpdate = self.isUpdate;
    copy.updateListenerOptions = self.updateListenerOptions;
    copy.rank = _rank;
    return copy;
}

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:CSSearchableItem.class]) return NO;
    CSSearchableItem *other = object;
    return [self.uniqueIdentifier isEqualToString:other.uniqueIdentifier] && [self.attributeSet isEqual:other.attributeSet];
}

- (NSUInteger)hash { return self.uniqueIdentifier.hash; }

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.uniqueIdentifier forKey:@"uniqueIdentifier"];
    [coder encodeObject:self.attributeSet forKey:@"attributeSet"];
    [coder encodeObject:self.expirationDate forKey:@"expirationDate"];
    [coder encodeBool:self.isUpdate forKey:@"isUpdate"];
    [coder encodeInteger:(NSInteger)self.updateListenerOptions forKey:@"updateListenerOptions"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [self initWithUniqueIdentifier:[coder decodeObjectOfClass:NSString.class forKey:@"uniqueIdentifier"]
                         domainIdentifier:nil
                             attributeSet:[coder decodeObjectOfClass:CSSearchableItemAttributeSet.class forKey:@"attributeSet"] ?: [CSSearchableItemAttributeSet new]];
    self.expirationDate = [coder decodeObjectOfClass:NSDate.class forKey:@"expirationDate"];
    self.isUpdate = [coder decodeBoolForKey:@"isUpdate"];
    self.updateListenerOptions = (CSSearchableItemUpdateListenerOptions)[coder decodeIntegerForKey:@"updateListenerOptions"];
    return self;
}
@end

@implementation CSSearchableIndex {
    NSObject *_index;
    NSFileProtectionType _protectionClass;
}

/// Where handlers are called, after what was asked before.
static dispatch_queue_t Queue(void) {
    static dispatch_queue_t queue;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ queue = dispatch_queue_create("CoreSpotlight.index", DISPATCH_QUEUE_SERIAL); });
    return queue;
}

static void Finish(void (^handler)(NSError *), NSInteger code) {
    if (!handler) return;
    NSError *error = code ? [NSError errorWithDomain:CSIndexErrorDomain code:code userInfo:nil] : nil;
    dispatch_async(Queue(), ^{ handler(error); });
}

+ (BOOL)isIndexingAvailable { return YES; }

+ (instancetype)defaultSearchableIndex {
    static CSSearchableIndex *index;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ index = [CSSearchableIndex new]; });
    return index;
}

- (instancetype)init {
    if ((self = [super init])) {
        _index = CSOpenIndex(nil);
        _protectionClass = NSFileProtectionCompleteUntilFirstUserAuthentication;
    }
    return self;
}

- (instancetype)initWithName:(NSString *)name { return [self initWithName:name protectionClass:nil]; }

- (instancetype)initWithName:(NSString *)name protectionClass:(NSFileProtectionType)protectionClass {
    if ((self = [super init])) {
        _index = CSOpenIndex(name ?: @"");
        _protectionClass = [protectionClass copy] ?: NSFileProtectionCompleteUntilFirstUserAuthentication;
    }
    return self;
}

- (NSFileProtectionType)protectionClass { return _protectionClass; }

- (void)indexSearchableItems:(NSArray<CSSearchableItem *> *)items completionHandler:(void (^)(NSError *))completionHandler {
    CSIndexItems(_index, items);
    Finish(completionHandler, 0);
}

- (void)deleteSearchableItemsWithIdentifiers:(NSArray<NSString *> *)identifiers completionHandler:(void (^)(NSError *))completionHandler {
    CSDeleteItems(_index, identifiers);
    Finish(completionHandler, 0);
}

- (void)deleteSearchableItemsWithDomainIdentifiers:(NSArray<NSString *> *)domainIdentifiers completionHandler:(void (^)(NSError *))completionHandler {
    CSDeleteDomains(_index, domainIdentifiers);
    Finish(completionHandler, 0);
}

- (void)deleteAllSearchableItemsWithCompletionHandler:(void (^)(NSError *))completionHandler {
    CSDeleteAll(_index);
    Finish(completionHandler, 0);
}

- (void)beginIndexBatch { CSBeginBatch(_index); }

- (void)endIndexBatchWithExpectedClientState:(NSData *)expectedClientState newClientState:(NSData *)newClientState
                           completionHandler:(void (^)(NSError *))completionHandler {
    Finish(completionHandler, CSEndBatch(_index, YES, expectedClientState, newClientState));
}

- (void)endIndexBatchWithClientState:(NSData *)clientState completionHandler:(void (^)(NSError *))completionHandler {
    Finish(completionHandler, CSEndBatch(_index, NO, nil, clientState));
}

- (void)fetchLastClientStateWithCompletionHandler:(void (^)(NSData *__strong, NSError *))completionHandler {
    NSData *state = CSClientState(_index);
    dispatch_async(Queue(), ^{ completionHandler(state, nil); });
}

/// Other programs' indexes can't be reached.
- (void)fetchDataForBundleIdentifier:(NSString *)bundleIdentifier itemIdentifier:(NSString *)itemIdentifier contentType:(UTType *)contentType
                   completionHandler:(void (^)(NSData *, NSError *))completionHandler {
    Finish(^(NSError *error) { completionHandler(nil, error); }, CSIndexErrorCodeIndexingUnsupported);
}
@end

@implementation CSSearchableIndexDescription {
    NSFileProtectionType _protectionClass;
}

- (NSFileProtectionType)protectionClass { return _protectionClass; }
- (id)copyWithZone:(NSZone *)zone { return self; }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeObject:_protectionClass forKey:@"protectionClass"]; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) _protectionClass = [coder decodeObjectOfClass:NSString.class forKey:@"protectionClass"];
    return self;
}
@end

// Nothing runs the extensions that these are for. They do what one does that overrides nothing.

@implementation CSImportExtension
- (BOOL)updateAttributes:(CSSearchableItemAttributeSet *)attributes forFileAtURL:(NSURL *)contentURL error:(NSError **)error { return YES; }
- (void)beginRequestWithExtensionContext:(NSExtensionContext *)context {}
@end

@implementation CSIndexExtensionRequestHandler
- (void)beginRequestWithExtensionContext:(NSExtensionContext *)context {}
- (void)searchableIndex:(CSSearchableIndex *)searchableIndex reindexAllSearchableItemsWithAcknowledgementHandler:(void (^)(void))acknowledgementHandler {
    acknowledgementHandler();
}
- (void)searchableIndex:(CSSearchableIndex *)searchableIndex reindexSearchableItemsWithIdentifiers:(NSArray<NSString *> *)identifiers
      acknowledgementHandler:(void (^)(void))acknowledgementHandler {
    acknowledgementHandler();
}
@end
