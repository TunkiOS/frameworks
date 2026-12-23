#import "Internal.h"

#pragma mark Keys

/// The properties that can be loaded, by which a program may ask whether they are.
static BOOL IsKnown(NSString *key, Class class) { return [key isEqual:@"playable"] || [class instancesRespondToSelector:NSSelectorFromString(key)]; }

static AVMediaType TypeName(uint32_t code) {
    uint32_t swapped = CFSwapInt32HostToBig(code);
    return [[NSString alloc] initWithBytes:&swapped length:4 encoding:NSISOLatin1StringEncoding];
}
/// What media of a type is like.
static BOOL HasCharacteristic(NSString *type, NSString *characteristic) {
    BOOL isWritten = [@[AVMediaTypeText, AVMediaTypeSubtitle, AVMediaTypeClosedCaption] containsObject:type];
    if ([characteristic isEqual:AVMediaCharacteristicVisual]) return [type isEqual:AVMediaTypeVideo] || isWritten;
    if ([characteristic isEqual:AVMediaCharacteristicAudible]) return [type isEqual:AVMediaTypeAudio];
    if ([characteristic isEqual:AVMediaCharacteristicLegible]) return isWritten;
    if ([characteristic isEqual:AVMediaCharacteristicFrameBased]) return [type isEqual:AVMediaTypeVideo] || [type isEqual:AVMediaTypeText];
    return [characteristic isEqual:AVMediaCharacteristicIsMainProgramContent];
}
static NSArray *Formats(NSArray<AVMetadataItem *> *items) {
    NSMutableOrderedSet *found = [NSMutableOrderedSet orderedSet];
    for (AVMetadataItem *item in items) {
        NSString *space = item.keySpace;
        if ([space isEqual:AVMetadataKeySpaceiTunes] || [space isEqual:@"itlk"]) [found addObject:AVMetadataFormatiTunesMetadata];
        else if ([space isEqual:AVMetadataKeySpaceISOUserData]) [found addObject:AVMetadataFormatISOUserData];
        else if ([space isEqual:AVMetadataKeySpaceQuickTimeUserData]) [found addObject:AVMetadataFormatQuickTimeUserData];
        else if ([space isEqual:AVMetadataKeySpaceQuickTimeMetadata]) [found addObject:AVMetadataFormatQuickTimeMetadata];
        else if ([space isEqual:AVMetadataKeySpaceID3]) [found addObject:AVMetadataFormatID3Metadata];
        else [found addObject:AVMetadataFormatUnknown];
    }
    return found.array;
}
static NSArray *OfFormat(NSArray<AVMetadataItem *> *items, NSString *format) {
    return [items filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(AVMetadataItem *item, NSDictionary *bindings) {
        return [Formats(@[item]).firstObject isEqual:format];
    }]];
}
static NSArray *Common(NSArray<AVMetadataItem *> *items) {
    return [items filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"commonKey != nil"]];
}

#pragma mark Assets

@implementation AVAsset {
    NSMutableDictionary<NSString *, NSNumber *> *_loaded;
    AVMediaSelection *_preferred;
    NSMutableDictionary<NSString *, id> *_groups;
}
+ (instancetype)assetWithURL:(NSURL *)URL {
    return (id)[[self == AVAsset.class ? AVURLAsset.class : self alloc] initWithURL:URL options:nil];
}
- (instancetype)init {
    if ((self = [super init])) _loaded = [NSMutableDictionary dictionary], _groups = [NSMutableDictionary dictionary];
    return self;
}
- (AVFXMovie *)movie { return nil; }
- (NSError *)fault { return nil; }
- (void)note:(NSString *)key { @synchronized (_loaded) { _loaded[key] = @YES; } }
- (AVKeyValueStatus)statusOfValueForKey:(NSString *)key error:(NSError **)outError {
    if (outError) *outError = nil;
    if (!IsKnown(key, self.class)) NSLog(@"-[AVAsset statusOfValueForKey:error:] invoked with unrecognized key %@.", key);
    @synchronized (_loaded) { if (!_loaded[key]) return AVKeyValueStatusUnknown; }
    NSError *fault = self.fault;
    if (!fault) return AVKeyValueStatusLoaded;
    if (outError) *outError = fault;
    return AVKeyValueStatusFailed;
}
- (void)loadValuesAsynchronouslyForKeys:(NSArray<NSString *> *)keys completionHandler:(void (^)(void))handler {
    AVFXAsync(^{
        [self movie];
        for (NSString *key in keys) if (self.fault || IsKnown(key, self.class)) [self note:key];
        if (handler) handler();
    });
}
/// Gives a handler something once the movie is open, or the error.
- (void)load:(void (^)(id value, NSError *error))handler value:(id (^)(void))value {
    AVFXAsync(^{
        [self movie];
        NSError *fault = self.fault;
        handler(fault ? nil : value(), fault);
    });
}
- (id)copyWithZone:(NSZone *)zone { return self; }

#pragma mark What it is

- (CMTime)duration {
    CMTime duration = self.movie ? self.movie.duration : CMTimeMake(0, 1);
    [self note:@"duration"];
    return duration;
}
- (float)preferredRate { return 1; }
- (float)preferredVolume { return 1; }
- (CGAffineTransform)preferredTransform { return CGAffineTransformIdentity; }
- (CGSize)naturalSize {
    AVAssetTrack *track = [self tracksWithMediaType:AVMediaTypeVideo].firstObject;
    return track ? track.naturalSize : CGSizeZero;
}
- (CMTime)minimumTimeOffsetFromLive { return kCMTimeInvalid; }
- (NSArray<NSURL *> *)constituentFileURLs { return nil; }
- (BOOL)providesPreciseDurationAndTiming { return YES; }
- (void)cancelLoading {}
- (AVAssetReferenceRestrictions)referenceRestrictions { return AVAssetReferenceRestrictionForbidNone; }
- (BOOL)hasProtectedContent { return NO; }
- (BOOL)canContainFragments { return NO; }
- (BOOL)containsFragments { return NO; }
- (CMTime)overallDurationHint { return kCMTimeInvalid; }
- (BOOL)isUsable { return self.fault == nil && self.tracks.count > 0; }
- (BOOL)isPlayable { [self note:@"playable"]; return self.isUsable; }
- (BOOL)isExportable { [self note:@"exportable"]; return self.isUsable; }
- (BOOL)isReadable { [self note:@"readable"]; return self.isUsable; }
- (BOOL)isComposable { [self note:@"composable"]; return self.isUsable; }
- (BOOL)isCompatibleWithAirPlayVideo { return self.isUsable; }

#pragma mark Tracks

- (NSArray<AVAssetTrack *> *)tracks { return @[]; }
- (AVAssetTrack *)trackWithTrackID:(CMPersistentTrackID)trackID {
    for (AVAssetTrack *track in self.tracks) if (track.trackID == trackID) return track;
    return nil;
}
- (NSArray<AVAssetTrack *> *)tracksWithMediaType:(AVMediaType)mediaType {
    return [self.tracks filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(AVAssetTrack *track, NSDictionary *bindings) {
        return [track.mediaType isEqual:mediaType];
    }]];
}
- (NSArray<AVAssetTrack *> *)tracksWithMediaCharacteristic:(AVMediaCharacteristic)mediaCharacteristic {
    return [self.tracks filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(AVAssetTrack *track, NSDictionary *bindings) {
        return [track hasMediaCharacteristic:mediaCharacteristic];
    }]];
}
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(void (^)(AVAssetTrack *, NSError *))completionHandler {
    [self load:completionHandler value:^{ return [self trackWithTrackID:trackID]; }];
}
- (void)loadTracksWithMediaType:(AVMediaType)mediaType completionHandler:(void (^)(NSArray<AVAssetTrack *> *, NSError *))completionHandler {
    [self load:completionHandler value:^{ return [self tracksWithMediaType:mediaType]; }];
}
- (void)loadTracksWithMediaCharacteristic:(AVMediaCharacteristic)mediaCharacteristic completionHandler:(void (^)(NSArray<AVAssetTrack *> *, NSError *))completionHandler {
    [self load:completionHandler value:^{ return [self tracksWithMediaCharacteristic:mediaCharacteristic]; }];
}
- (NSArray<AVAssetTrackGroup *> *)trackGroups {
    // The tracks of sound are what one is chosen of.
    NSArray *numbers = [[self tracksWithMediaType:AVMediaTypeAudio] valueForKey:@"trackID"];
    return numbers.count ? @[[[AVAssetTrackGroup alloc] initWithNumbers:numbers]] : @[];
}
- (CMPersistentTrackID)unusedTrackID {
    CMPersistentTrackID highest = 0;
    for (AVAssetTrack *track in self.tracks) highest = MAX(highest, track.trackID);
    return highest + 1;
}
- (void)findUnusedTrackIDWithCompletionHandler:(void (^)(CMPersistentTrackID, NSError *))completionHandler {
    AVFXAsync(^{
        [self movie];
        completionHandler(self.fault ? kCMPersistentTrackID_Invalid : self.unusedTrackID, self.fault);
    });
}

#pragma mark Metadata

- (NSArray<AVMetadataItem *> *)metadata {
    NSArray *metadata = self.movie.metadata ?: @[];
    [self note:@"metadata"];
    return metadata;
}
- (NSArray<AVMetadataItem *> *)commonMetadata {
    NSArray *metadata = Common(self.metadata);
    [self note:@"commonMetadata"];
    return metadata;
}
- (NSArray<AVMetadataFormat> *)availableMetadataFormats { return Formats(self.metadata); }
- (NSArray<AVMetadataItem *> *)metadataForFormat:(AVMetadataFormat)format { return OfFormat(self.metadata, format); }
- (void)loadMetadataForFormat:(AVMetadataFormat)format completionHandler:(void (^)(NSArray<AVMetadataItem *> *, NSError *))completionHandler {
    [self load:completionHandler value:^{ return [self metadataForFormat:format]; }];
}
- (AVMetadataItem *)creationDate {
    for (AVMetadataItem *item in self.metadata) if ([item.commonKey isEqual:AVMetadataCommonKeyCreationDate]) return item;
    return nil;
}
- (NSString *)lyrics {
    for (AVMetadataItem *item in self.metadata) {
        if ([item.identifier isEqual:AVMetadataIdentifieriTunesMetadataLyrics] || [item.identifier isEqual:AVMetadataIdentifierID3MetadataUnsynchronizedLyric]) return item.stringValue;
    }
    return nil;
}

#pragma mark Chapters

- (NSString *)chapterLanguage {
    for (AVFXTrack *track in self.movie.tracks) {
        for (AVFXTrack *chapters in self.movie.tracks) if (track.chapterTrack && track.chapterTrack == chapters.trackID) return AVFXLanguageTag(chapters.language) ?: @"und";
    }
    return @"und";
}
- (NSArray<NSLocale *> *)availableChapterLocales {
    return self.movie.chapterCount ? @[[NSLocale localeWithLocaleIdentifier:self.chapterLanguage]] : @[];
}
- (NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsWithTitleLocale:(NSLocale *)locale containingItemsWithCommonKeys:(NSArray<AVMetadataKey> *)commonKeys {
    NSMutableArray *groups = [NSMutableArray array];
    if (![self.availableChapterLocales.firstObject.localeIdentifier isEqual:locale.localeIdentifier]) return groups;
    for (NSInteger index = 0; index < self.movie.chapterCount; index++) {
        CMTimeRange range;
        NSString *title = [self.movie chapter:index range:&range];
        AVMetadataItem *item = AVFXMakeItem(AVMetadataKeySpaceCommon, AVMetadataCommonKeyTitle, title, locale.localeIdentifier, nil, nil);
        item.state.time = range.start, item.state.duration = range.duration;
        [groups addObject:[[AVTimedMetadataGroup alloc] initWithItems:@[item] timeRange:range]];
    }
    return groups;
}
- (NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsBestMatchingPreferredLanguages:(NSArray<NSString *> *)preferredLanguages {
    NSLocale *locale = self.availableChapterLocales.firstObject;
    if (!locale || !AVFXSortLanguages(@[locale.localeIdentifier], preferredLanguages).count) return @[];
    return [self chapterMetadataGroupsWithTitleLocale:locale containingItemsWithCommonKeys:nil];
}
- (void)loadChapterMetadataGroupsWithTitleLocale:(NSLocale *)locale containingItemsWithCommonKeys:(NSArray<AVMetadataKey> *)commonKeys completionHandler:(void (^)(NSArray<AVTimedMetadataGroup *> *, NSError *))completionHandler {
    [self load:completionHandler value:^{ return [self chapterMetadataGroupsWithTitleLocale:locale containingItemsWithCommonKeys:commonKeys]; }];
}
- (void)loadChapterMetadataGroupsBestMatchingPreferredLanguages:(NSArray<NSString *> *)preferredLanguages completionHandler:(void (^)(NSArray<AVTimedMetadataGroup *> *, NSError *))completionHandler {
    [self load:completionHandler value:^{ return [self chapterMetadataGroupsBestMatchingPreferredLanguages:preferredLanguages]; }];
}

#pragma mark Selection

- (NSArray<AVMediaCharacteristic> *)availableMediaCharacteristicsWithMediaSelectionOptions {
    NSMutableArray *found = [NSMutableArray array];
    for (NSString *characteristic in @[AVMediaCharacteristicAudible, AVMediaCharacteristicLegible]) {
        if ([self mediaSelectionGroupForMediaCharacteristic:characteristic]) [found addObject:characteristic];
    }
    [self note:@"availableMediaCharacteristicsWithMediaSelectionOptions"];
    return found;
}
- (AVMediaSelectionGroup *)mediaSelectionGroupForMediaCharacteristic:(AVMediaCharacteristic)mediaCharacteristic {
    BOOL isSound = [mediaCharacteristic isEqual:AVMediaCharacteristicAudible];
    if (!isSound && ![mediaCharacteristic isEqual:AVMediaCharacteristicLegible]) return nil;
    NSMutableArray *tracks = [NSMutableArray array];
    for (AVAssetTrack *track in self.tracks) {
        if (isSound ? [track.mediaType isEqual:AVMediaTypeAudio] : [@[AVMediaTypeSubtitle, AVMediaTypeClosedCaption] containsObject:track.mediaType]) [tracks addObject:track];
    }
    @synchronized (_groups) {
        if (_groups[mediaCharacteristic] || !tracks.count) return _groups[mediaCharacteristic];
        NSInteger number = isSound ? 1 : 2, chosen = 0;
        while (chosen + 1 < (NSInteger)tracks.count && ![tracks[chosen] isEnabled]) chosen++;
        NSMutableArray *options = [NSMutableArray array];
        for (AVAssetTrack *track in tracks) {
            [options addObject:[[AVMediaSelectionOption alloc] initWithTrack:track group:number isDefault:[tracks[chosen] isEnabled] && track == tracks[chosen]]];
        }
        return _groups[mediaCharacteristic] = [[AVMediaSelectionGroup alloc] initWithAsset:self options:options characteristic:mediaCharacteristic number:number];
    }
}
- (void)loadMediaSelectionGroupForMediaCharacteristic:(AVMediaCharacteristic)mediaCharacteristic completionHandler:(void (^)(AVMediaSelectionGroup *, NSError *))completionHandler {
    [self load:completionHandler value:^{ return [self mediaSelectionGroupForMediaCharacteristic:mediaCharacteristic]; }];
}
- (AVMediaSelection *)preferredMediaSelection { return [[AVMediaSelection alloc] initWithAsset:self]; }
- (NSArray<AVMediaSelection *> *)allMediaSelections {
    NSArray<NSDictionary *> *choices = @[@{}];
    for (NSString *characteristic in self.availableMediaCharacteristicsWithMediaSelectionOptions) {
        NSMutableArray *more = [NSMutableArray array];
        AVMediaSelectionGroup *group = [self mediaSelectionGroupForMediaCharacteristic:characteristic];
        for (NSDictionary *choice in choices) {
            for (AVMediaSelectionOption *option in group.options) {
                NSMutableDictionary *one = [choice mutableCopy];
                one[characteristic] = option;
                [more addObject:one];
            }
        }
        choices = more;
    }
    NSMutableArray *found = [NSMutableArray array];
    for (NSDictionary *choice in choices) {
        AVMediaSelection *selection = self.preferredMediaSelection;
        for (NSString *characteristic in choice) [selection choose:choice[characteristic] in:[self mediaSelectionGroupForMediaCharacteristic:characteristic]];
        [found addObject:selection];
    }
    return found;
}
@end

#pragma mark Assets of files

@implementation AVURLAsset {
    NSURL *_location;
    NSDictionary *_options;
    NSUUID *_session;
    AVFXMovie *_movie;
    NSError *_fault;
    BOOL _isOpened;
    NSArray *_tracks;
    AVAssetResourceLoader *_loader;
    AVAssetCache *_cache;
}
+ (instancetype)URLAssetWithURL:(NSURL *)URL options:(NSDictionary<NSString *, id> *)options { return [[self alloc] initWithURL:URL options:options]; }
- (instancetype)initWithURL:(NSURL *)URL options:(NSDictionary<NSString *, id> *)options {
    if (!URL) REFUSE("invalid parameter not satisfying: URL != nil");
    if ((self = [super init])) {
        _location = [URL copy], _options = [options copy], _session = [NSUUID UUID];
        _loader = [AVAssetResourceLoader made];
    }
    return self;
}
- (NSURL *)URL { return _location; }
- (NSUUID *)httpSessionIdentifier { return _session; }
- (AVAssetResourceLoader *)resourceLoader { return _loader; }
- (AVAssetCache *)assetCache { return _cache ?: (_cache = [AVAssetCache made]); }
- (void)cancelLoading { [_loader cancel]; }

/// What goes with the error of something at an address that can't be used.
- (NSError *)error:(AVError)code :(OSStatus)status {
    return AVFXError(code, status, @{NSURLErrorKey: _location, @"AVErrorFailedDependenciesKey": @[@"Duration"]});
}
- (AVFXMovie *)movie {
    @synchronized (_loader) {
        if (_isOpened) return _movie;
        NSInteger fault = 0;
        NSString *scheme = _location.scheme.lowercaseString;
        NSURL *location = _location;
        AVFXLoader *bytes = nil;
        NSError *refused = nil;
        BOOL isKnown = _location.isFileURL || [@[@"http", @"https", @"data", @"ftp"] containsObject:scheme ?: @""];
        if (!isKnown) bytes = [_loader load:&location error:&refused];
        if (isKnown || bytes || ![location isEqual:_location]) {
            _movie = [AVFXMovie open:location.isFileURL ? location.path : location.absoluteString loader:bytes fault:&fault];
        }
        if (refused) _fault = refused;
        else if (!isKnown && !bytes && !_movie) _fault = [self error:AVErrorUnknown :-12894];
        // Core Media's numbers for a file that isn't there, and for one that isn't a movie.
        else if (!_movie) _fault = fault == 1 ? [self error:AVErrorUnknown :-17913] : [self error:AVErrorFileFailedToParse :-12848];
        _isOpened = YES;
        return _movie;
    }
}
- (NSError *)fault {
    [self movie];
    return _fault;
}
- (Class)trackClass { return AVAssetTrack.class; }
- (NSArray<AVAssetTrack *> *)tracks {
    AVFXMovie *movie = self.movie;
    [self note:@"tracks"];
    @synchronized (_loader) {
        if (!_tracks) {
            NSMutableArray *tracks = [NSMutableArray array];
            for (AVFXTrack *track in movie.tracks) [tracks addObject:[[self.trackClass alloc] initWithAsset:self core:track]];
            _tracks = tracks;
        }
        return _tracks;
    }
}
- (NSString *)description { return [NSString stringWithFormat:@"<%@: %p, URL = %@>", self.class, self, _location.absoluteString]; }

#pragma mark What can be played

+ (NSArray<AVFileType> *)audiovisualTypes { return AVFXReadableTypes(NO); }
+ (NSArray<NSString *> *)audiovisualMIMETypes { return AVFXReadableTypes(YES); }
+ (NSArray<UTType *> *)audiovisualContentTypes {
    NSMutableArray *types = [NSMutableArray array];
    for (NSString *name in self.audiovisualTypes) {
        UTType *type = [UTType typeWithIdentifier:name];
        if (type) [types addObject:type];
    }
    return types;
}
+ (BOOL)isPlayableExtendedMIMEType:(NSString *)extendedMIMEType { return AVFXCanPlay(extendedMIMEType); }
- (NSArray<AVAssetVariant *> *)variants { return @[]; }
- (AVMediaExtensionProperties *)mediaExtensionProperties { return nil; }
- (NSURL *)sidecarURL { return nil; }
- (BOOL)mayRequireContentKeysForMediaDataProcessing { return NO; }
- (void)contentKeySession:(AVContentKeySession *)contentKeySession didProvideContentKey:(AVContentKey *)contentKey {}
+ (void)setUpConnectionForURL:(NSURL *)url options:(NSDictionary<NSString *, id> *)options completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) AVFXAsync(^{ completionHandler(nil); });
}

- (AVAssetTrack *)compatibleTrackForCompositionTrack:(AVCompositionTrack *)compositionTrack {
    for (AVCompositionTrackSegment *segment in compositionTrack.segments) {
        if (![segment.sourceURL isEqual:_location]) continue;
        AVAssetTrack *track = [self trackWithTrackID:segment.sourceTrackID];
        if ([track.mediaType isEqual:compositionTrack.mediaType]) return track;
    }
    return compositionTrack.segments.count ? [self tracksWithMediaType:compositionTrack.mediaType].firstObject : nil;
}
- (void)findCompatibleTrackForCompositionTrack:(AVCompositionTrack *)compositionTrack completionHandler:(void (^)(AVAssetTrack *, NSError *))completionHandler {
    [self load:completionHandler value:^{ return [self compatibleTrackForCompositionTrack:compositionTrack]; }];
}

#pragma mark Dragging and pasting

+ (NSArray<NSString *> *)readableTypeIdentifiersForItemProvider { return self.audiovisualTypes; }
+ (instancetype)objectWithItemProviderData:(NSData *)data typeIdentifier:(NSString *)typeIdentifier error:(NSError **)outError {
    NSString *extension = [UTType typeWithIdentifier:typeIdentifier].preferredFilenameExtension ?: @"mov";
    NSURL *place = [[NSURL fileURLWithPath:NSTemporaryDirectory()] URLByAppendingPathComponent:[NSUUID.UUID.UUIDString stringByAppendingPathExtension:extension]];
    return [data writeToURL:place options:NSDataWritingAtomic error:outError] ? [[self alloc] initWithURL:place options:nil] : nil;
}
+ (NSArray<NSString *> *)writableTypeIdentifiersForItemProvider { return self.audiovisualTypes; }
- (NSProgress *)loadDataWithTypeIdentifier:(NSString *)typeIdentifier forItemProviderCompletionHandler:(void (^)(NSData *, NSError *))completionHandler {
    AVFXAsync(^{
        NSError *error = nil;
        NSData *data = [NSData dataWithContentsOfURL:self.URL options:NSDataReadingMappedIfSafe error:&error];
        completionHandler(data, error);
    });
    return nil;
}
@end

@implementation AVAssetCache
+ (AVAssetCache *)made { return [[self alloc] initMade]; }
- (instancetype)initMade { return [super init]; }
- (BOOL)isPlayableOffline { return NO; }
- (NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsInMediaSelectionGroup:(AVMediaSelectionGroup *)mediaSelectionGroup { return @[]; }
- (NSDictionary *)mediaPresentationSettingsForMediaSelectionGroup:(AVMediaSelectionGroup *)mediaSelectionGroup { return @{}; }
- (NSArray<NSString *> *)mediaPresentationLanguagesForMediaSelectionGroup:(AVMediaSelectionGroup *)mediaSelectionGroup { return @[]; }
@end

#pragma mark Assets that grow

@implementation AVFragmentedAsset {
    @package
    NSInteger _minders;
}
+ (instancetype)fragmentedAssetWithURL:(NSURL *)URL options:(NSDictionary<NSString *, id> *)options { return [[self alloc] initWithURL:URL options:options]; }
- (Class)trackClass { return AVFragmentedAssetTrack.class; }
- (NSArray<AVFragmentedAssetTrack *> *)tracks { return (id)super.tracks; }
- (AVFragmentedAssetTrack *)trackWithTrackID:(CMPersistentTrackID)trackID { return (id)[super trackWithTrackID:trackID]; }
- (NSArray<AVFragmentedAssetTrack *> *)tracksWithMediaType:(AVMediaType)mediaType { return (id)[super tracksWithMediaType:mediaType]; }
- (NSArray<AVFragmentedAssetTrack *> *)tracksWithMediaCharacteristic:(AVMediaCharacteristic)mediaCharacteristic { return (id)[super tracksWithMediaCharacteristic:mediaCharacteristic]; }
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(void (^)(AVFragmentedAssetTrack *, NSError *))completionHandler {
    [super loadTrackWithTrackID:trackID completionHandler:(id)completionHandler];
}
- (void)loadTracksWithMediaType:(AVMediaType)mediaType completionHandler:(void (^)(NSArray<AVFragmentedAssetTrack *> *, NSError *))completionHandler {
    [super loadTracksWithMediaType:mediaType completionHandler:(id)completionHandler];
}
- (void)loadTracksWithMediaCharacteristic:(AVMediaCharacteristic)mediaCharacteristic completionHandler:(void (^)(NSArray<AVFragmentedAssetTrack *> *, NSError *))completionHandler {
    [super loadTracksWithMediaCharacteristic:mediaCharacteristic completionHandler:(id)completionHandler];
}
- (BOOL)isAssociatedWithFragmentMinder { return _minders > 0; }
@end
@implementation AVFragmentedAssetTrack
@end

@implementation AVFragmentedAssetMinder {
    NSMutableArray *_assets;
    NSTimeInterval _interval;
}
+ (instancetype)fragmentedAssetMinderWithAsset:(AVAsset<AVFragmentMinding> *)asset mindingInterval:(NSTimeInterval)mindingInterval {
    return [[self alloc] initWithAsset:asset mindingInterval:mindingInterval];
}
- (instancetype)initWithAsset:(AVAsset<AVFragmentMinding> *)asset mindingInterval:(NSTimeInterval)mindingInterval {
    if ((self = [super init])) {
        _assets = [NSMutableArray array], _interval = mindingInterval;
        [self addFragmentedAsset:asset];
    }
    return self;
}
- (void)dealloc { for (AVAsset<AVFragmentMinding> *asset in _assets) [self count:-1 of:asset]; }
- (void)count:(NSInteger)change of:(AVAsset<AVFragmentMinding> *)asset {
    if ([asset isKindOfClass:AVFragmentedAsset.class]) ((AVFragmentedAsset *)asset)->_minders += change;
}
- (NSTimeInterval)mindingInterval { return _interval; }
- (void)setMindingInterval:(NSTimeInterval)interval { _interval = interval; }
- (NSArray<AVAsset<AVFragmentMinding> *> *)assets { return [_assets copy]; }
- (void)addFragmentedAsset:(AVAsset<AVFragmentMinding> *)asset {
    if (!asset || [_assets indexOfObjectIdenticalTo:asset] != NSNotFound) return;
    [_assets addObject:asset];
    [self count:1 of:asset];
}
- (void)removeFragmentedAsset:(AVAsset<AVFragmentMinding> *)asset {
    if ([_assets indexOfObjectIdenticalTo:asset] == NSNotFound) return;
    [_assets removeObjectIdenticalTo:asset];
    [self count:-1 of:asset];
}
@end

#pragma mark Tracks

@implementation AVAssetTrack {
    __weak AVAsset *_owner;
    AVFXTrack *_core;
    NSURL *_location;
    NSArray *_formats, *_segments;
}
- (instancetype)initWithAsset:(AVAsset *)asset core:(AVFXTrack *)core {
    if ((self = [super init])) {
        _owner = asset, _core = core;
        if ([asset isKindOfClass:AVURLAsset.class]) _location = ((AVURLAsset *)asset).URL;
    }
    return self;
}
- (AVFXTrack *)core { return _core; }
- (NSURL *)location { return _location; }
- (AVAsset *)asset { return _owner; }
- (CMPersistentTrackID)trackID { return _core.trackID; }
- (AVMediaType)mediaType { return TypeName(_core.type); }
- (NSArray *)formatDescriptions {
    @synchronized (self) {
        if (!_formats) {
            id description = CFBridgingRelease(AVFXCopyDescription(_core.format));
            _formats = description ? @[description] : @[];
        }
        return _formats;
    }
}
- (BOOL)isPlayable { return YES; }
- (BOOL)isDecodable { return YES; }
- (BOOL)isEnabled { return _core.isEnabled; }
- (BOOL)isSelfContained { return YES; }
- (long long)totalSampleDataLength { return _core.byteCount; }
- (BOOL)hasMediaCharacteristic:(AVMediaCharacteristic)mediaCharacteristic { return HasCharacteristic(self.mediaType, mediaCharacteristic); }
- (CMTimeRange)timeRange { return CMTimeRangeMake(CMTimeMake(0, 1), _core.duration); }
- (CMTimeScale)naturalTimeScale { return _core.timescale; }
- (float)estimatedDataRate { return _core.bitRate; }
- (NSString *)languageCode { return _core.language ?: @"und"; }
- (NSString *)extendedLanguageTag { return nil; }
- (CGSize)naturalSize { return _core.size; }
- (CGAffineTransform)preferredTransform { return _core ? _core.transform : CGAffineTransformIdentity; }
- (float)preferredVolume { return _core.volume; }
- (BOOL)hasAudioSampleDependencies { return NO; }
- (float)nominalFrameRate { return _core.rate; }
- (CMTime)minFrameDuration { return _core.pictureDuration; }
- (BOOL)requiresFrameReordering { return _core.reorders; }
- (NSArray<AVAssetTrackSegment *> *)segments {
    @synchronized (self) {
        CMTimeRange range = CMTimeRangeMake(kCMTimeZero, _core.duration);
        return _segments ?: (_segments = @[[[AVAssetTrackSegment alloc] initWithMapping:(CMTimeMapping){range, range}]]);
    }
}
- (AVAssetTrackSegment *)segmentForTrackTime:(CMTime)trackTime {
    NSArray<AVAssetTrackSegment *> *segments = self.segments;
    for (AVAssetTrackSegment *segment in segments) if (CMTimeRangeContainsTime(segment.timeMapping.target, trackTime)) return segment;
    return segments.lastObject;
}
- (CMTime)samplePresentationTimeForTrackTime:(CMTime)trackTime { return [_core sampleTimeAt:trackTime]; }
- (void)loadSegmentForTrackTime:(CMTime)trackTime completionHandler:(void (^)(AVAssetTrackSegment *, NSError *))completionHandler {
    AVFXAsync(^{ completionHandler([self segmentForTrackTime:trackTime], nil); });
}
- (void)loadSamplePresentationTimeForTrackTime:(CMTime)trackTime completionHandler:(void (^)(CMTime, NSError *))completionHandler {
    AVFXAsync(^{ completionHandler([self samplePresentationTimeForTrackTime:trackTime], nil); });
}

- (NSArray<AVMetadataItem *> *)metadata { return _core.metadata ?: @[]; }
- (NSArray<AVMetadataItem *> *)commonMetadata { return Common(self.metadata); }
- (NSArray<AVMetadataFormat> *)availableMetadataFormats { return Formats(self.metadata); }
- (NSArray<AVMetadataItem *> *)metadataForFormat:(AVMetadataFormat)format { return OfFormat(self.metadata, format); }
- (void)loadMetadataForFormat:(AVMetadataFormat)format completionHandler:(void (^)(NSArray<AVMetadataItem *> *, NSError *))completionHandler {
    AVFXAsync(^{ completionHandler([self metadataForFormat:format], nil); });
}

- (NSArray<AVTrackAssociationType> *)availableTrackAssociationTypes { return _core.chapterTrack ? @[AVTrackAssociationTypeChapterList] : @[]; }
- (NSArray<AVAssetTrack *> *)associatedTracksOfType:(AVTrackAssociationType)trackAssociationType {
    BOOL isChapters = [trackAssociationType isEqual:AVTrackAssociationTypeChapterList] && _core.chapterTrack;
    AVAssetTrack *track = isChapters ? [_owner trackWithTrackID:_core.chapterTrack] : nil;
    return track ? @[track] : @[];
}
- (void)loadAssociatedTracksOfType:(AVTrackAssociationType)trackAssociationType completionHandler:(void (^)(NSArray<AVAssetTrack *> *, NSError *))completionHandler {
    AVFXAsync(^{ completionHandler([self associatedTracksOfType:trackAssociationType], nil); });
}

- (BOOL)canProvideSampleCursors { return NO; }
- (AVSampleCursor *)makeSampleCursorWithPresentationTimeStamp:(CMTime)presentationTimeStamp { return nil; }
- (AVSampleCursor *)makeSampleCursorAtFirstSampleInDecodeOrder { return nil; }
- (AVSampleCursor *)makeSampleCursorAtLastSampleInDecodeOrder { return nil; }

- (id)copyWithZone:(NSZone *)zone { return self; }
- (AVKeyValueStatus)statusOfValueForKey:(NSString *)key error:(NSError **)outError {
    if (outError) *outError = nil;
    return IsKnown(key, self.class) ? AVKeyValueStatusLoaded : AVKeyValueStatusUnknown;
}
- (void)loadValuesAsynchronouslyForKeys:(NSArray<NSString *> *)keys completionHandler:(void (^)(void))handler { if (handler) AVFXAsync(handler); }
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p, trackID = %d, mediaType = %@>", self.class, self, self.trackID, self.mediaType];
}
@end

@implementation AVAssetTrackSegment {
    CMTimeMapping _mapping;
}
- (instancetype)initWithMapping:(CMTimeMapping)mapping {
    if ((self = [super init])) _mapping = mapping;
    return self;
}
- (CMTimeMapping)timeMapping { return _mapping; }
- (BOOL)isEmpty { return !CMTIMERANGE_IS_VALID(_mapping.source); }
- (BOOL)isEqual:(AVAssetTrackSegment *)other {
    if (self == other) return YES;
    if (![other isKindOfClass:AVAssetTrackSegment.class]) return NO;
    CMTimeMapping mapping = other.timeMapping;
    return CMTimeRangeEqual(_mapping.source, mapping.source) && CMTimeRangeEqual(_mapping.target, mapping.target);
}
- (NSUInteger)hash { return (NSUInteger)(CMTimeGetSeconds(_mapping.target.start) * 1000); }
@end

@implementation AVAssetTrackGroup {
    NSArray *_numbers;
}
- (instancetype)initWithNumbers:(NSArray<NSNumber *> *)numbers {
    if ((self = [super init])) _numbers = [numbers copy];
    return self;
}
- (NSArray<NSNumber *> *)trackIDs { return _numbers; }
- (id)copyWithZone:(NSZone *)zone { return self; }
@end

#pragma mark Choices

@implementation AVMediaSelectionOption {
    AVAssetTrack *_track;
    NSInteger _group;
    BOOL _isDefault;
}
- (instancetype)initWithTrack:(AVAssetTrack *)track group:(NSInteger)group isDefault:(BOOL)isDefault {
    if ((self = [super init])) _track = track, _group = group, _isDefault = isDefault;
    return self;
}
- (AVAssetTrack *)track { return _track; }
- (AVMediaType)mediaType { return _track.mediaType; }
- (NSArray<NSNumber *> *)mediaSubTypes {
    NSMutableArray *codes = [NSMutableArray array];
    for (id format in _track.formatDescriptions) [codes addObject:@(CMFormatDescriptionGetMediaSubType((__bridge CMFormatDescriptionRef)format))];
    return codes;
}
- (BOOL)hasMediaCharacteristic:(AVMediaCharacteristic)mediaCharacteristic { return [_track hasMediaCharacteristic:mediaCharacteristic]; }
- (BOOL)isPlayable { return _track.playable; }
- (NSString *)extendedLanguageTag { return _track.extendedLanguageTag ?: AVFXLanguageTag(_track.languageCode); }
- (NSLocale *)locale {
    NSString *tag = self.extendedLanguageTag;
    return tag ? [NSLocale localeWithLocaleIdentifier:tag] : nil;
}
- (NSArray<AVMetadataItem *> *)commonMetadata { return _track.commonMetadata; }
- (NSArray<NSString *> *)availableMetadataFormats { return _track.availableMetadataFormats; }
- (NSArray<AVMetadataItem *> *)metadataForFormat:(NSString *)format { return [_track metadataForFormat:format]; }
- (AVMediaSelectionOption *)associatedMediaSelectionOptionInMediaSelectionGroup:(AVMediaSelectionGroup *)mediaSelectionGroup { return nil; }
- (id)propertyList {
    NSMutableDictionary *list = [@{@"MediaSelectionGroupID": @(_group), @"MediaSelectionOptionsPersistentID": @(_track.trackID)} mutableCopy];
    if (_track.languageCode) list[@"MediaSelectionOptionsLanguageCode"] = _track.languageCode;
    if (self.extendedLanguageTag) list[@"MediaSelectionOptionsExtendedLanguageTag"] = self.extendedLanguageTag;
    return list;
}
- (NSString *)displayNameWithLocale:(NSLocale *)locale {
    for (AVMetadataItem *item in self.commonMetadata) if ([item.commonKey isEqual:AVMetadataCommonKeyTitle] && item.stringValue) return item.stringValue;
    NSString *tag = self.extendedLanguageTag;
    return (tag ? [locale displayNameForKey:NSLocaleIdentifier value:tag] : nil) ?: @"Unknown";
}
- (NSString *)displayName { return [self displayNameWithLocale:NSLocale.currentLocale]; }
- (id)copyWithZone:(NSZone *)zone { return self; }
- (NSString *)description {
    NSMutableArray *codes = [NSMutableArray array];
    for (NSNumber *code in self.mediaSubTypes) [codes addObject:[NSString stringWithFormat:@"'%@'", TypeName(code.unsignedIntValue)]];
    return [NSString stringWithFormat:@"<%@: %p, language = %@, mediaType = '%@', mediaSubTypes = {%@}, default = %@>", self.class, self, self.extendedLanguageTag,
            self.mediaType, [codes componentsJoinedByString:@", "], _isDefault ? @"YES" : @"NO"];
}
- (BOOL)isDefault { return _isDefault; }
@end

@implementation AVMediaSelectionGroup {
    __weak AVAsset *_asset;
    NSArray<AVMediaSelectionOption *> *_options;
    NSString *_characteristic;
    NSInteger _number;
}
- (instancetype)initWithAsset:(AVAsset *)asset options:(NSArray<AVMediaSelectionOption *> *)options characteristic:(NSString *)characteristic number:(NSInteger)number {
    if ((self = [super init])) _asset = asset, _options = [options copy], _characteristic = characteristic, _number = number;
    return self;
}
- (NSString *)characteristic { return _characteristic; }
- (NSInteger)number { return _number; }
- (NSArray<AVMediaSelectionOption *> *)options { return _options; }
- (AVMediaSelectionOption *)defaultOption {
    for (AVMediaSelectionOption *option in _options) if (option.isDefault) return option;
    return nil;
}
- (BOOL)allowsEmptySelection { return YES; }
- (AVMediaSelectionOption *)mediaSelectionOptionWithPropertyList:(id)plist {
    for (AVMediaSelectionOption *option in _options) if ([option.propertyList isEqual:plist]) return option;
    return nil;
}
- (AVCustomMediaSelectionScheme *)customMediaSelectionScheme { return nil; }
- (id)copyWithZone:(NSZone *)zone { return self; }
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p, options = %@, allowsEmptySelection = %@>", self.class, self, _options, self.allowsEmptySelection ? @"YES" : @"NO"];
}

+ (NSArray<AVMediaSelectionOption *> *)playableMediaSelectionOptionsFromArray:(NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions {
    return [mediaSelectionOptions filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"playable == YES"]];
}
+ (NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsFromArray:(NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions filteredAndSortedAccordingToPreferredLanguages:(NSArray<NSString *> *)preferredLanguages {
    NSMutableArray *tags = [NSMutableArray array], *found = [NSMutableArray array];
    for (AVMediaSelectionOption *option in mediaSelectionOptions) [tags addObject:option.extendedLanguageTag ?: NSNull.null];
    for (NSNumber *index in AVFXSortLanguages(tags, preferredLanguages)) [found addObject:mediaSelectionOptions[index.unsignedIntegerValue]];
    return found;
}
+ (NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsFromArray:(NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions withLocale:(NSLocale *)locale {
    return [self mediaSelectionOptionsFromArray:mediaSelectionOptions filteredAndSortedAccordingToPreferredLanguages:@[locale.localeIdentifier]];
}
+ (NSArray<AVMediaSelectionOption *> *)options:(NSArray<AVMediaSelectionOption *> *)options having:(NSArray *)characteristics wanted:(BOOL)wanted {
    return [options filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(AVMediaSelectionOption *option, NSDictionary *bindings) {
        for (NSString *characteristic in characteristics) if ([option hasMediaCharacteristic:characteristic] != wanted) return NO;
        return YES;
    }]];
}
+ (NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsFromArray:(NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions withMediaCharacteristics:(NSArray<AVMediaCharacteristic> *)mediaCharacteristics {
    return [self options:mediaSelectionOptions having:mediaCharacteristics wanted:YES];
}
+ (NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsFromArray:(NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions withoutMediaCharacteristics:(NSArray<AVMediaCharacteristic> *)mediaCharacteristics {
    return [self options:mediaSelectionOptions having:mediaCharacteristics wanted:NO];
}
@end

@implementation AVMediaSelection {
    @package
    __weak AVAsset *_asset;
    NSMutableDictionary<NSString *, id> *_choices;
    NSMutableSet<NSString *> *_manual;
}
- (instancetype)initWithAsset:(AVAsset *)asset {
    if (!(self = [super init])) return nil;
    _asset = asset, _choices = [NSMutableDictionary dictionary], _manual = [NSMutableSet set];
    for (NSString *characteristic in asset.availableMediaCharacteristicsWithMediaSelectionOptions) {
        [self chooseAutomaticallyIn:[asset mediaSelectionGroupForMediaCharacteristic:characteristic]];
        [_manual removeAllObjects];
    }
    return self;
}
- (AVAsset *)asset { return _asset; }
- (NSDictionary<NSString *, id> *)choices { return [_choices copy]; }
- (void)choose:(AVMediaSelectionOption *)option in:(AVMediaSelectionGroup *)group {
    if (!group || (option && ![group.options containsObject:option])) return;
    _choices[group.characteristic] = option ?: NSNull.null;
    [_manual addObject:group.characteristic];
}
- (void)chooseAutomaticallyIn:(AVMediaSelectionGroup *)group {
    if (!group) return;
    // Sound is heard by itself. Text is only shown when it is chosen.
    AVMediaSelectionOption *option = [group.characteristic isEqual:AVMediaCharacteristicAudible] ? group.defaultOption : nil;
    _choices[group.characteristic] = option ?: NSNull.null;
    [_manual removeObject:group.characteristic];
}
- (AVMediaSelectionOption *)selectedMediaOptionInMediaSelectionGroup:(AVMediaSelectionGroup *)mediaSelectionGroup {
    id option = mediaSelectionGroup ? _choices[mediaSelectionGroup.characteristic] : nil;
    return option == NSNull.null || ![mediaSelectionGroup.options containsObject:option] ? nil : option;
}
- (BOOL)mediaSelectionCriteriaCanBeAppliedAutomaticallyToMediaSelectionGroup:(AVMediaSelectionGroup *)mediaSelectionGroup {
    return mediaSelectionGroup && ![_manual containsObject:mediaSelectionGroup.characteristic];
}
- (id)as:(Class)class {
    AVMediaSelection *copy = [class alloc];
    copy = [copy initWithAsset:nil];
    copy->_asset = _asset;
    [copy->_choices setDictionary:_choices];
    [copy->_manual setSet:_manual];
    return copy;
}
- (id)copyWithZone:(NSZone *)zone { return [self as:AVMediaSelection.class]; }
- (id)mutableCopyWithZone:(NSZone *)zone { return [self as:AVMutableMediaSelection.class]; }
- (BOOL)isEqual:(AVMediaSelection *)other {
    return self == other || ([other isKindOfClass:AVMediaSelection.class] && other->_asset == _asset && [other->_choices isEqual:_choices]);
}
- (NSUInteger)hash { return _choices.hash; }
@end
@implementation AVMutableMediaSelection
- (void)selectMediaOption:(AVMediaSelectionOption *)mediaSelectionOption inMediaSelectionGroup:(AVMediaSelectionGroup *)mediaSelectionGroup {
    [self choose:mediaSelectionOption in:mediaSelectionGroup];
}
@end
