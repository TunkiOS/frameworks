#import "Internal.h"

NSImage *WLPageIcon(void) {
    static NSImage *icon;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        icon = [[NSImage imageNamed:NSImageNameNetwork] copy];
        icon.size = NSMakeSize(16, 16);
    });
    return icon;
}

@implementation WebHistoryItem
@synthesize URLString = _URLString, title = _title, lastVisitedTimeInterval = _lastVisitedTimeInterval, alternateTitle = _alternateTitle;

- (instancetype)initWithURLString:(NSString *)address title:(NSString *)title lastVisitedTimeInterval:(NSTimeInterval)time {
    if ((self = [super init])) {
        _URLString = [address copy];
        _title = [title copy];
        _lastVisitedTimeInterval = time;
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    WebHistoryItem *copy = [[self.class allocWithZone:zone] initWithURLString:self.URLString title:self.title lastVisitedTimeInterval:self.lastVisitedTimeInterval];
    copy->_alternateTitle = [self.alternateTitle copy];
    return copy;
}

- (NSString *)originalURLString { return self.URLString; }
- (NSImage *)icon { return WLPageIcon(); }
/// QUIRK: the notification doesn't say of which item it is. Observed on macOS 27.0; `testHistory` pins it.
- (void)setAlternateTitle:(NSString *)title {
    _alternateTitle = [title copy];
    [NSNotificationCenter.defaultCenter postNotificationName:WebHistoryItemChangedNotification object:nil];
}

// Those with the same address are equal.
- (BOOL)isEqual:(id)other { return [other isKindOfClass:WebHistoryItem.class] && [self.URLString isEqual:[other URLString]]; }
- (NSUInteger)hash { return self.URLString.hash; }
- (NSString *)description { return [NSString stringWithFormat:@"%@ %@", super.description, self.URLString]; }

@end

@implementation WebHistory {
    id _visited;
}
@synthesize historyItemLimit = _historyItemLimit, historyAgeInDaysLimit = _historyAgeInDaysLimit;

static WebHistory *shared;
+ (WebHistory *)optionalSharedHistory { return shared; }
+ (void)setOptionalSharedHistory:(WebHistory *)history { shared = history; }

- (instancetype)init {
    if ((self = [super init])) {
        _visited = WLVisitedMake();
        _historyItemLimit = 1000;
        _historyAgeInDaysLimit = 7;
    }
    return self;
}

- (void)post:(NSString *)name items:(NSArray *)items {
    [NSNotificationCenter.defaultCenter postNotificationName:name object:self userInfo:items ? @{WebHistoryItemsKey: items} : nil];
}
- (void)add:(WebHistoryItem *)item { WLVisitedAdd(_visited, item, item.URLString, item.lastVisitedTimeInterval); }
- (void)addItems:(NSArray *)items {
    for (WebHistoryItem *item in items) if (item.URLString) [self add:item];
    [self post:WebHistoryItemsAddedNotification items:[items copy]];
}
- (void)removeItems:(NSArray *)items {
    for (WebHistoryItem *item in items) if (item.URLString) WLVisitedRemove(_visited, item.URLString);
    [self post:WebHistoryItemsRemovedNotification items:[items copy]];
}
- (void)removeAllItems {
    NSArray *items = WLVisitedItems(_visited);
    if (!items.count) return;
    WLVisitedRemoveAll(_visited);
    [self post:WebHistoryAllItemsRemovedNotification items:items];
}

- (NSArray *)orderedLastVisitedDays {
    NSMutableArray *days = [NSMutableArray new];
    for (NSDate *day in WLVisitedDays(_visited)) [days addObject:[NSCalendarDate dateWithTimeIntervalSinceReferenceDate:day.timeIntervalSinceReferenceDate]];
    return days;
}
- (NSArray *)orderedItemsLastVisitedOnDay:(NSCalendarDate *)day {
    NSArray *items = day ? WLVisitedItemsOnDay(_visited, day) : @[];
    return items.count ? items : nil;
}
- (WebHistoryItem *)itemForURL:(NSURL *)url { return url ? WLVisitedItem(_visited, url.absoluteString) : nil; }

// The file's format is as Apple's on macOS 27.0; `testHistory` pins it. The address has the empty key.
static NSString *const DatesKey = @"WebHistoryDates", *const VersionKey = @"WebHistoryFileVersion", *const TitleKey = @"title", *const DateKey = @"lastVisitedDate", *const AddressKey = @"";

- (BOOL)saveToURL:(NSURL *)url error:(NSError **)error {
    NSMutableArray *saved = [NSMutableArray new];
    for (WebHistoryItem *item in WLVisitedItems(_visited)) {
        NSMutableDictionary *entry = [@{AddressKey: item.URLString, DateKey: [NSString stringWithFormat:@"%.1f", item.lastVisitedTimeInterval]} mutableCopy];
        entry[TitleKey] = item.title;
        [saved addObject:entry];
    }
    NSData *data = [NSPropertyListSerialization dataWithPropertyList:@{DatesKey: saved, VersionKey: @1} format:NSPropertyListBinaryFormat_v1_0 options:0 error:error];
    if (![data writeToURL:url options:NSDataWritingAtomic error:error]) return NO;
    [self post:WebHistorySavedNotification items:nil];
    return YES;
}
- (BOOL)loadFromURL:(NSURL *)url error:(NSError **)error {
    NSData *data = [NSData dataWithContentsOfURL:url options:0 error:error];
    NSDictionary *list = data ? [NSPropertyListSerialization propertyListWithData:data options:0 format:NULL error:error] : nil;
    if (!list) return NO;
    NSArray *saved = [list isKindOfClass:NSDictionary.class] ? list[DatesKey] : nil;
    if (![saved isKindOfClass:NSArray.class] || [list[VersionKey] intValue] != 1) {
        if (error) *error = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFileReadCorruptFileError userInfo:@{NSURLErrorKey: url}];
        return NO;
    }
    NSMutableArray<WebHistoryItem *> *items = [NSMutableArray new];
    for (NSDictionary *entry in saved) {
        if (![entry isKindOfClass:NSDictionary.class] || ![entry[AddressKey] isKindOfClass:NSString.class]) continue;
        NSString *title = [entry[TitleKey] isKindOfClass:NSString.class] ? entry[TitleKey] : nil;
        id date = entry[DateKey];
        [items addObject:[[WebHistoryItem alloc] initWithURLString:entry[AddressKey] title:title lastVisitedTimeInterval:[date respondsToSelector:@selector(doubleValue)] ? [date doubleValue] : 0]];
    }
    for (NSNumber *index in WLVisitedKept([items valueForKey:@"lastVisitedTimeInterval"], self.historyAgeInDaysLimit, self.historyItemLimit)) {
        WebHistoryItem *item = items[index.unsignedIntegerValue], *known = WLVisitedItem(_visited, item.URLString);
        if (!known || known.lastVisitedTimeInterval < item.lastVisitedTimeInterval) [self add:item];
    }
    [self post:WebHistoryLoadedNotification items:nil];
    return YES;
}

@end

@implementation WebBackForwardList {
    id _list;
}

- (instancetype)init {
    if ((self = [super init])) _list = WLListMake();
    return self;
}
- (void)addItem:(WebHistoryItem *)item {
    if (item) WLListAdd(_list, item);
}
- (void)goBack { WLListMove(_list, -1); }
- (void)goForward { WLListMove(_list, 1); }
- (void)goToItem:(WebHistoryItem *)item {
    if (item) WLListMoveTo(_list, item);
}
- (WebHistoryItem *)itemAtIndex:(int)index { return WLListItem(_list, index); }
- (WebHistoryItem *)backItem { return WLListItem(_list, -1); }
- (WebHistoryItem *)currentItem { return WLListItem(_list, 0); }
- (WebHistoryItem *)forwardItem { return WLListItem(_list, 1); }
- (NSArray *)backListWithLimit:(int)limit { return WLListItems(_list, NO, limit); }
- (NSArray *)forwardListWithLimit:(int)limit { return WLListItems(_list, YES, limit); }
- (int)backListCount { return (int)WLListCount(_list, NO); }
- (int)forwardListCount { return (int)WLListCount(_list, YES); }
- (BOOL)containsItem:(WebHistoryItem *)item { return item && WLListContains(_list, item); }
- (int)capacity { return (int)WLListCapacity(_list); }
- (void)setCapacity:(int)capacity { WLListSetCapacity(_list, capacity); }

@end
