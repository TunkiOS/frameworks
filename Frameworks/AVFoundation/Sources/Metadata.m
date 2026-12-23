#import "Internal.h"

#pragma mark Items

@implementation AVFXItem
- (instancetype)init {
    if ((self = [super init])) _time = _duration = kCMTimeInvalid;
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    AVFXItem *copy = [AVFXItem new];
    copy.space = _space, copy.tag = _tag, copy.dataType = _dataType, copy.key = _key, copy.value = _value, copy.locale = _locale;
    copy.time = _time, copy.duration = _duration, copy.extra = _extra, copy.start = _start;
    copy.handler = _handler, copy.status = _status, copy.error = _error;
    return copy;
}
@end

@interface AVMetadataItemValueRequest ()
- (instancetype)initWithItem:(AVMetadataItem *)item;
@property (strong) id value;
@property (strong) NSError *error;
@property (readonly) dispatch_semaphore_t done;
@end

AVMetadataItem *AVFXMakeItem(NSString *space, id key, id value, NSString *tag, NSString *dataType, NSDictionary *extra) {
    AVFXItem *state = [AVFXItem new];
    state.space = space, state.key = key, state.value = value, state.tag = tag, state.dataType = dataType, state.extra = extra;
    return [[AVMetadataItem alloc] initWithState:state];
}

static NSString *TagOf(NSLocale *locale) { return [locale.localeIdentifier stringByReplacingOccurrencesOfString:@"_" withString:@"-"]; }

@implementation AVMetadataItem {
    AVFXItem *_state;
}
- (instancetype)init { return [self initWithState:[AVFXItem new]]; }
- (instancetype)initWithState:(AVFXItem *)state {
    if ((self = [super init])) _state = state;
    return self;
}
- (AVFXItem *)state { return _state; }

- (AVMetadataIdentifier)identifier { return _state.key && _state.space ? AVFXIdentifier(_state.key, _state.space) : nil; }
- (id<NSObject, NSCopying>)key { return _state.key; }
- (AVMetadataKeySpace)keySpace { return _state.space; }
- (AVMetadataKey)commonKey { return AVFXCommonKey(self.identifier); }
- (NSString *)extendedLanguageTag { return _state.tag ?: TagOf(_state.locale); }
- (NSLocale *)locale {
    if (_state.locale || !_state.tag) return _state.locale;
    return [NSLocale localeWithLocaleIdentifier:_state.tag];
}
- (CMTime)time { return _state.time; }
- (CMTime)duration { return _state.duration; }
- (NSString *)dataType { return _state.dataType; }
- (NSDictionary<AVMetadataExtraAttributeKey, id> *)extraAttributes { return _state.extra; }
- (NSDate *)startDate { return _state.start; }

/// Asks the handler of an item that has one for the value, once.
- (void)load {
    @synchronized (_state) {
        if (!_state.handler || _state.status != AVKeyValueStatusUnknown) return;
        _state.status = AVKeyValueStatusLoading;
        AVMetadataItemValueRequest *request = [[AVMetadataItemValueRequest alloc] initWithItem:self];
        _state.handler(request);
        dispatch_semaphore_wait(request.done, DISPATCH_TIME_FOREVER);
        _state.value = request.value;
        _state.error = request.error;
        _state.status = request.error ? AVKeyValueStatusFailed : AVKeyValueStatusLoaded;
    }
}
- (id<NSObject, NSCopying>)value {
    [self load];
    return _state.value;
}
- (NSString *)stringValue {
    id value = self.value;
    return [value isKindOfClass:NSString.class] ? value : [value isKindOfClass:NSNumber.class] ? [value stringValue] : nil;
}
- (NSNumber *)numberValue {
    id value = self.value;
    if ([value isKindOfClass:NSNumber.class]) return value;
    if (![value isKindOfClass:NSString.class]) return nil;
    NSNumberFormatter *reader = [NSNumberFormatter new];
    reader.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    reader.numberStyle = NSNumberFormatterDecimalStyle;
    return [reader numberFromString:value];
}
- (NSDate *)dateValue {
    id value = self.value;
    if ([value isKindOfClass:NSDate.class]) return value;
    if (![value isKindOfClass:NSString.class]) return nil;
    NSDateFormatter *reader = [NSDateFormatter new];
    reader.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    reader.timeZone = [NSTimeZone timeZoneForSecondsFromGMT:0];
    for (NSString *format in @[@"yyyy-MM-dd'T'HH:mm:ssZZZZZ", @"yyyy-MM-dd'T'HH:mm:ssZ", @"yyyy-MM-dd'T'HH:mm:ss.SSSSSSZZZZZ", @"yyyy-MM-dd'T'HH:mm:ss",
                               @"yyyy-MM-dd HH:mm:ss", @"yyyy-MM-dd", @"yyyy-MM", @"yyyy"]) {
        reader.dateFormat = format;
        NSDate *date = [reader dateFromString:value];
        if (date) return date;
    }
    return nil;
}
- (NSData *)dataValue {
    id value = self.value;
    return [value isKindOfClass:NSData.class] ? value : nil;
}

- (AVKeyValueStatus)statusOfValueForKey:(NSString *)key error:(NSError **)outError {
    @synchronized (_state) {
        if (outError) *outError = _state.error;
        return _state.handler ? _state.status : AVKeyValueStatusLoaded;
    }
}
- (void)loadValuesAsynchronouslyForKeys:(NSArray<NSString *> *)keys completionHandler:(void (^)(void))handler {
    AVFXAsync(^{
        [self load];
        if (handler) handler();
    });
}

- (id)copyWithZone:(NSZone *)zone { return [[AVMetadataItem alloc] initWithState:[_state copy]]; }
- (id)mutableCopyWithZone:(NSZone *)zone { return [[AVMutableMetadataItem alloc] initWithState:[_state copy]]; }

static BOOL Same(id one, id other) { return one == other || [one isEqual:other]; }
- (BOOL)isEqual:(AVMetadataItem *)other {
    if (self == other) return YES;
    if (![other isKindOfClass:AVMetadataItem.class]) return NO;
    AVFXItem *mine = _state, *theirs = other.state;
    return Same(self.identifier, other.identifier) && Same(self.extendedLanguageTag, other.extendedLanguageTag) && Same(self.value, other.value)
        && Same(mine.extra ?: @{}, theirs.extra ?: @{}) && Same(mine.start, theirs.start)
        && CMTIME_COMPARE_INLINE(mine.time, ==, theirs.time) && CMTIME_COMPARE_INLINE(mine.duration, ==, theirs.duration);
}
- (NSUInteger)hash { return self.identifier.hash; }
- (NSString *)description {
    id key = _state.key;
    NSString *text = [key description];
    if ([key isKindOfClass:NSNumber.class]) {
        uint32_t code = CFSwapInt32HostToBig([key unsignedIntValue]);
        text = [[NSString alloc] initWithBytes:&code length:4 encoding:NSISOLatin1StringEncoding];
    }
    CFStringRef time = CMTimeCopyDescription(NULL, _state.time), duration = CMTimeCopyDescription(NULL, _state.duration);
    NSString *made = [NSString stringWithFormat:@"<%@: %p, identifier=%@, keySpace=%@, key class = %@, key=%@, commonKey=%@, extendedLanguageTag=%@, dataType=%@, "
        @"time=%@, duration=%@, startDate=%@, extras=%@, value class=%@, value=%@>", self.class, self, self.identifier, _state.space, [key class], text, self.commonKey,
        self.extendedLanguageTag, _state.dataType, time, duration, _state.start, _state.extra ?: @{}, [(id)_state.value class], _state.value];
    CFRelease(time);
    CFRelease(duration);
    return made;
}

#pragma mark Choosing items

+ (NSArray<AVMetadataItem *> *)metadataItemsFromArray:(NSArray<AVMetadataItem *> *)metadataItems filteredAndSortedAccordingToPreferredLanguages:(NSArray<NSString *> *)preferredLanguages {
    NSMutableArray *tags = [NSMutableArray array], *found = [NSMutableArray array];
    for (AVMetadataItem *item in metadataItems) [tags addObject:item.extendedLanguageTag ?: NSNull.null];
    for (NSNumber *index in AVFXSortLanguages(tags, preferredLanguages)) [found addObject:metadataItems[index.unsignedIntegerValue]];
    return found;
}
+ (NSArray<AVMetadataItem *> *)metadataItemsFromArray:(NSArray<AVMetadataItem *> *)metadataItems withLocale:(NSLocale *)locale {
    return [self metadataItemsFromArray:metadataItems filteredAndSortedAccordingToPreferredLanguages:locale ? @[TagOf(locale)] : @[]];
}
+ (NSArray<AVMetadataItem *> *)metadataItemsFromArray:(NSArray<AVMetadataItem *> *)metadataItems filteredByIdentifier:(AVMetadataIdentifier)identifier {
    NSString *common = [AVFXIdentifierSpace(identifier) isEqual:AVMetadataKeySpaceCommon] ? AVFXCommonKey(identifier) : nil;
    return [metadataItems filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(AVMetadataItem *item, NSDictionary *bindings) {
        return [item.identifier isEqual:identifier] || (common && [item.commonKey isEqual:common]);
    }]];
}
+ (NSArray<AVMetadataItem *> *)metadataItemsFromArray:(NSArray<AVMetadataItem *> *)metadataItems withKey:(id)key keySpace:(AVMetadataKeySpace)keySpace {
    return [metadataItems filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(AVMetadataItem *item, NSDictionary *bindings) {
        BOOL isCommon = [keySpace isEqual:AVMetadataKeySpaceCommon];
        if (keySpace && ![item.keySpace isEqual:keySpace] && !(isCommon && item.commonKey)) return NO;
        return !key || [(id)item.key isEqual:key] || (isCommon && [item.commonKey isEqual:key]);
    }]];
}
+ (NSArray<AVMetadataItem *> *)metadataItemsFromArray:(NSArray<AVMetadataItem *> *)metadataItems filteredByMetadataItemFilter:(AVMetadataItemFilter *)metadataItemFilter {
    return [metadataItems filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(AVMetadataItem *item, NSDictionary *bindings) {
        return AVFXIsForSharing(item.identifier);
    }]];
}

#pragma mark Names

+ (AVMetadataIdentifier)identifierForKey:(id)key keySpace:(AVMetadataKeySpace)keySpace { return AVFXIdentifier(key, keySpace); }
+ (AVMetadataKeySpace)keySpaceForIdentifier:(AVMetadataIdentifier)identifier { return AVFXIdentifierSpace(identifier); }
+ (id)keyForIdentifier:(AVMetadataIdentifier)identifier { return AVFXIdentifierKey(identifier); }

+ (AVMetadataItem *)metadataItemWithPropertiesOfMetadataItem:(AVMetadataItem *)metadataItem valueLoadingHandler:(void (^)(AVMetadataItemValueRequest *))handler {
    AVFXItem *state = [metadataItem.state copy];
    state.value = nil, state.error = nil, state.status = AVKeyValueStatusUnknown, state.handler = handler;
    return [[AVMetadataItem alloc] initWithState:state];
}
@end

@implementation AVMutableMetadataItem
+ (AVMutableMetadataItem *)metadataItem { return [self new]; }
#define ITEM(Type, name, Setter, field) \
- (Type)name { return super.name; } \
- (void)Setter:(Type)value { self.state.field = value; }
ITEM(CMTime, time, setTime, time)
ITEM(CMTime, duration, setDuration, duration)
ITEM(NSString *, dataType, setDataType, dataType)
ITEM(NSDictionary *, extraAttributes, setExtraAttributes, extra)
ITEM(NSDate *, startDate, setStartDate, start)
ITEM(AVMetadataKeySpace, keySpace, setKeySpace, space)
ITEM(id, key, setKey, key)
- (AVMetadataIdentifier)identifier { return super.identifier; }
- (void)setIdentifier:(AVMetadataIdentifier)identifier {
    NSString *space = AVFXIdentifierSpace(identifier);
    if (!space) {
        REFUSE("Bad identifier. Identifier should be of the form \"<keySpace>/<key>\". Try using +identifierForKey:keySpace: to generate an identifier from key and keySpace.");
    }
    self.state.space = space, self.state.key = AVFXIdentifierKey(identifier);
}
- (NSString *)extendedLanguageTag { return super.extendedLanguageTag; }
- (void)setExtendedLanguageTag:(NSString *)tag { self.state.tag = tag, self.state.locale = nil; }
- (NSLocale *)locale { return super.locale; }
- (void)setLocale:(NSLocale *)locale { self.state.locale = locale, self.state.tag = nil; }
- (id<NSObject, NSCopying>)value { return super.value; }
- (void)setValue:(id<NSObject, NSCopying>)value { self.state.handler = nil, self.state.value = value; }
@end

@implementation AVMetadataItemFilter
+ (AVMetadataItemFilter *)metadataItemFilterForSharing { return [self new]; }
@end

@implementation AVMetadataItemValueRequest {
    __weak AVMetadataItem *_item;
    BOOL _isAnswered;
}
- (instancetype)initWithItem:(AVMetadataItem *)item {
    if ((self = [super init])) _item = item, _done = dispatch_semaphore_create(0);
    return self;
}
- (AVMetadataItem *)metadataItem { return _item; }
- (void)answer:(id)value :(NSError *)error {
    @synchronized (self) {
        if (_isAnswered) return;
        _isAnswered = YES, _value = value, _error = error;
    }
    dispatch_semaphore_signal(_done);
}
- (void)respondWithValue:(id<NSObject, NSCopying>)value { [self answer:value :nil]; }
- (void)respondWithError:(NSError *)error { [self answer:nil :error ?: AVFXError(AVErrorUnknown, 0, nil)]; }
@end

#pragma mark Groups

@implementation AVMetadataGroup
- (NSArray<AVMetadataItem *> *)items { return @[]; }
- (NSString *)classifyingLabel { return nil; }
- (NSString *)uniqueID { return nil; }
@end

@interface AVTimedMetadataGroup () {
@package
    NSArray *_kept;
    CMTimeRange _range;
}
@end
@implementation AVTimedMetadataGroup
- (instancetype)init { return [self initWithItems:@[] timeRange:kCMTimeRangeInvalid]; }
- (instancetype)initWithItems:(NSArray<AVMetadataItem *> *)items timeRange:(CMTimeRange)timeRange {
    if ((self = [super init])) _kept = [items copy] ?: @[], _range = timeRange;
    return self;
}
- (instancetype)initWithSampleBuffer:(CMSampleBufferRef)sampleBuffer {
    CMFormatDescriptionRef format = sampleBuffer ? CMSampleBufferGetFormatDescription(sampleBuffer) : NULL;
    CMBlockBufferRef block = sampleBuffer ? CMSampleBufferGetDataBuffer(sampleBuffer) : NULL;
    if (!format || !block || CMFormatDescriptionGetMediaSubType(format) != kCMMetadataFormatType_Boxed) return nil;
    NSMutableData *data = [NSMutableData dataWithLength:CMBlockBufferGetDataLength(block)];
    if (CMBlockBufferCopyDataBytes(block, 0, data.length, data.mutableBytes)) return nil;
    NSMutableArray *items = [NSMutableArray array];
    const uint8_t *bytes = data.bytes;
    // Each box is a size, the number of its key, and the value.
    for (size_t at = 0; at + 8 <= data.length;) {
        uint32_t size = CFSwapInt32BigToHost(*(const uint32_t *)(bytes + at)), number = CFSwapInt32BigToHost(*(const uint32_t *)(bytes + at + 4));
        if (size < 8 || at + size > data.length) break;
        NSDictionary *entry = (__bridge NSDictionary *)CMMetadataFormatDescriptionGetKeyWithLocalID(format, number);
        NSData *key = entry[(__bridge NSString *)kCMMetadataFormatDescriptionKey_Value], *content = [data subdataWithRange:NSMakeRange(at + 8, size - 8)];
        uint32_t code = CFSwapInt32HostToBig([entry[(__bridge NSString *)kCMMetadataFormatDescriptionKey_Namespace] unsignedIntValue]);
        NSString *space = [[NSString alloc] initWithBytes:&code length:4 encoding:NSISOLatin1StringEncoding];
        NSString *identifier = key ? AVFXIdentifier(key, space) : nil;
        if (identifier) {
            [items addObject:AVFXMakeItem(space, AVFXIdentifierKey(identifier), [[NSString alloc] initWithData:content encoding:NSUTF8StringEncoding] ?: content,
                                          entry[(__bridge NSString *)kCMMetadataFormatDescriptionKey_LanguageTag], nil, nil)];
        }
        at += size;
    }
    CMTime duration = CMSampleBufferGetDuration(sampleBuffer);
    return [self initWithItems:items timeRange:CMTimeRangeMake(CMSampleBufferGetPresentationTimeStamp(sampleBuffer), CMTIME_IS_VALID(duration) ? duration : kCMTimeZero)];
}
- (CMTimeRange)timeRange { return _range; }
- (NSArray<AVMetadataItem *> *)items { return _kept; }
- (CMMetadataFormatDescriptionRef)copyFormatDescription {
    NSMutableArray *specifications = [NSMutableArray array];
    for (AVMetadataItem *item in _kept) {
        if (!item.identifier) continue;
        NSMutableDictionary *one = [NSMutableDictionary dictionaryWithObject:item.identifier forKey:(__bridge NSString *)kCMMetadataFormatDescriptionMetadataSpecificationKey_Identifier];
        id value = item.value;
        NSString *type = [value isKindOfClass:NSNumber.class] ? (__bridge NSString *)kCMMetadataBaseDataType_Float64
            : [value isKindOfClass:NSData.class] ? (__bridge NSString *)kCMMetadataBaseDataType_RawData : (__bridge NSString *)kCMMetadataBaseDataType_UTF8;
        one[(__bridge NSString *)kCMMetadataFormatDescriptionMetadataSpecificationKey_DataType] = item.dataType ?: type;
        if (item.extendedLanguageTag) one[(__bridge NSString *)kCMMetadataFormatDescriptionMetadataSpecificationKey_ExtendedLanguageTag] = item.extendedLanguageTag;
        if (![specifications containsObject:one]) [specifications addObject:one];
    }
    CMMetadataFormatDescriptionRef made = NULL;
    if (specifications.count) {
        CMMetadataFormatDescriptionCreateWithMetadataSpecifications(NULL, kCMMetadataFormatType_Boxed, (__bridge CFArrayRef)specifications, &made);
    }
    return made;
}
- (id)copyWithZone:(NSZone *)zone { return [[AVTimedMetadataGroup alloc] initWithItems:self.items timeRange:self.timeRange]; }
- (id)mutableCopyWithZone:(NSZone *)zone { return [[AVMutableTimedMetadataGroup alloc] initWithItems:self.items timeRange:self.timeRange]; }
- (NSString *)description {
    NSString *range = CFBridgingRelease(CMTimeRangeCopyDescription(NULL, _range));
    return [NSString stringWithFormat:@"<%@: %p, timeRange=%@, items=%@>", self.class, self, range, _kept];
}
@end
@implementation AVMutableTimedMetadataGroup
- (CMTimeRange)timeRange { return super.timeRange; }
- (void)setTimeRange:(CMTimeRange)timeRange { _range = timeRange; }
- (NSArray<AVMetadataItem *> *)items { return super.items; }
- (void)setItems:(NSArray<AVMetadataItem *> *)items { _kept = [items copy] ?: @[]; }
@end

@interface AVDateRangeMetadataGroup () {
@package
    NSArray *_kept;
    NSDate *_start, *_end;
}
@end
@implementation AVDateRangeMetadataGroup
- (instancetype)initWithItems:(NSArray<AVMetadataItem *> *)items startDate:(NSDate *)startDate endDate:(NSDate *)endDate {
    if ((self = [super init])) _kept = [items copy] ?: @[], _start = [startDate copy], _end = [endDate copy];
    return self;
}
- (NSDate *)startDate { return _start; }
- (NSDate *)endDate { return _end; }
- (NSArray<AVMetadataItem *> *)items { return _kept; }
- (id)copyWithZone:(NSZone *)zone { return [[AVDateRangeMetadataGroup alloc] initWithItems:_kept startDate:_start endDate:_end]; }
- (id)mutableCopyWithZone:(NSZone *)zone { return [[AVMutableDateRangeMetadataGroup alloc] initWithItems:_kept startDate:_start endDate:_end]; }
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p, startDate=%@, endDate=%@ classifyingLabel=%@ uniqueID=%@ items=%@>", self.class, self, _start, _end,
            self.classifyingLabel, self.uniqueID, _kept];
}
@end
@implementation AVMutableDateRangeMetadataGroup
- (NSDate *)startDate { return super.startDate; }
- (void)setStartDate:(NSDate *)startDate { _start = [startDate copy]; }
- (NSDate *)endDate { return super.endDate; }
- (void)setEndDate:(NSDate *)endDate { _end = [endDate copy]; }
- (NSArray<AVMetadataItem *> *)items { return super.items; }
- (void)setItems:(NSArray<AVMetadataItem *> *)items { _kept = [items copy] ?: @[]; }
@end
