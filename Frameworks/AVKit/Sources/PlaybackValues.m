#import <AVKit/AVKit.h>
#if !TARGET_OS_OSX

// What controls for playing are told: values that don't change, equal when all they hold is. Times are equal when they are the same
// time, whatever their scales.

static BOOL same(id a, id b) { return a == b || [a isEqual:b]; }
static BOOL sameTime(CMTime a, CMTime b) { return CMTimeCompare(a, b) == 0; }
/// The same for equal times: their scales don't count.
static NSUInteger hashOfTime(CMTime time) { return @(CMTimeGetSeconds(time)).hash; }

@implementation AVPlaybackUserInterfaceTimelineSegment

+ (BOOL)supportsSecureCoding { return YES; }

- (instancetype)initWithTimeRange:(CMTimeRange)timeRange segmentType:(AVPlaybackUserInterfaceTimelineSegmentType)segmentType marked:(BOOL)marked
           requiresLinearPlayback:(BOOL)requiresLinearPlayback identifier:(NSString *)identifier {
    if ((self = [super init])) {
        _timeRange = timeRange;
        _segmentType = segmentType;
        _marked = marked;
        _requiresLinearPlayback = requiresLinearPlayback;
        _identifier = [identifier copy];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithTimeRange:[coder decodeCMTimeRangeForKey:@"timeRange"] segmentType:[coder decodeIntegerForKey:@"segmentType"]
                            marked:[coder decodeBoolForKey:@"marked"] requiresLinearPlayback:[coder decodeBoolForKey:@"requiresLinearPlayback"]
                        identifier:[coder decodeObjectOfClass:NSString.class forKey:@"identifier"]];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeCMTimeRange:_timeRange forKey:@"timeRange"];
    [coder encodeInteger:_segmentType forKey:@"segmentType"];
    [coder encodeBool:_marked forKey:@"marked"];
    [coder encodeBool:_requiresLinearPlayback forKey:@"requiresLinearPlayback"];
    [coder encodeObject:_identifier forKey:@"identifier"];
}

- (id)copyWithZone:(NSZone *)zone { return self; }
- (NSUInteger)hash { return hashOfTime(_timeRange.start) ^ _segmentType ^ _identifier.hash; }

- (BOOL)isEqual:(AVPlaybackUserInterfaceTimelineSegment *)other {
    if (![other isKindOfClass:AVPlaybackUserInterfaceTimelineSegment.class]) return NO;
    return sameTime(_timeRange.start, other.timeRange.start) && sameTime(_timeRange.duration, other.timeRange.duration)
        && _segmentType == other.segmentType && _marked == other.marked && _requiresLinearPlayback == other.requiresLinearPlayback
        && same(_identifier, other.identifier);
}

@end

@implementation AVPlaybackUserInterfaceMediaSelectionOption

+ (BOOL)supportsSecureCoding { return YES; }

- (instancetype)initWithDisplayName:(NSString *)displayName identifier:(NSString *)identifier extendedLanguageTag:(NSString *)extendedLanguageTag
               mediaCharacteristics:(NSArray<AVMediaCharacteristic> *)mediaCharacteristics {
    if ((self = [super init])) {
        _displayName = [displayName copy];
        _identifier = [identifier copy];
        _extendedLanguageTag = [extendedLanguageTag copy];
        _mediaCharacteristics = [mediaCharacteristics copy];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSString *name = [coder decodeObjectOfClass:NSString.class forKey:@"displayName"];
    NSString *identifier = [coder decodeObjectOfClass:NSString.class forKey:@"identifier"];
    if (!name || !identifier) return nil;
    return [self initWithDisplayName:name identifier:identifier extendedLanguageTag:[coder decodeObjectOfClass:NSString.class forKey:@"extendedLanguageTag"]
                mediaCharacteristics:[coder decodeArrayOfObjectsOfClass:NSString.class forKey:@"mediaCharacteristics"] ?: @[]];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_displayName forKey:@"displayName"];
    [coder encodeObject:_identifier forKey:@"identifier"];
    [coder encodeObject:_extendedLanguageTag forKey:@"extendedLanguageTag"];
    [coder encodeObject:_mediaCharacteristics forKey:@"mediaCharacteristics"];
}

- (id)copyWithZone:(NSZone *)zone { return self; }
- (NSUInteger)hash { return _displayName.hash ^ _identifier.hash; }

- (BOOL)isEqual:(AVPlaybackUserInterfaceMediaSelectionOption *)other {
    if (![other isKindOfClass:AVPlaybackUserInterfaceMediaSelectionOption.class]) return NO;
    return same(_displayName, other.displayName) && same(_identifier, other.identifier) && same(_extendedLanguageTag, other.extendedLanguageTag)
        && same(_mediaCharacteristics, other.mediaCharacteristics);
}

@end

@interface AVPlaybackUserInterfaceContentArtwork ()
- (instancetype)initWithSize:(CGSize)size __attribute__((objc_designated_initializer));
@end

@interface AVPlaybackUserInterfaceContentURLArtwork ()
- (instancetype)initWithURL:(NSURL *)url contentType:(UTType *)type size:(CGSize)size __attribute__((objc_designated_initializer));
@end

@implementation AVPlaybackUserInterfaceContentArtwork

+ (BOOL)supportsSecureCoding { return YES; }

+ (AVPlaybackUserInterfaceContentURLArtwork *)artworkWithURL:(NSURL *)url contentType:(UTType *)type size:(CGSize)size {
    return [[AVPlaybackUserInterfaceContentURLArtwork alloc] initWithURL:url contentType:type size:size];
}

- (instancetype)initWithSize:(CGSize)size {
    if ((self = [super init])) _size = size;
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder { return [self initWithSize:[coder decodeCGSizeForKey:@"size"]]; }
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeCGSize:_size forKey:@"size"]; }
- (id)copyWithZone:(NSZone *)zone { return self; }
- (NSUInteger)hash { return @(_size.width).hash ^ @(_size.height).hash << 1; }

- (BOOL)isEqual:(AVPlaybackUserInterfaceContentArtwork *)other {
    return [other isKindOfClass:AVPlaybackUserInterfaceContentArtwork.class] && [other class] == [self class] && CGSizeEqualToSize(_size, other.size);
}

@end

@implementation AVPlaybackUserInterfaceContentURLArtwork

+ (BOOL)supportsSecureCoding { return YES; }

- (instancetype)initWithURL:(NSURL *)url contentType:(UTType *)type size:(CGSize)size {
    if ((self = [super initWithSize:size])) {
        _url = [url copy];
        _contentType = [type copy];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSURL *url = [coder decodeObjectOfClass:NSURL.class forKey:@"url"];
    UTType *type = [coder decodeObjectOfClass:UTType.class forKey:@"contentType"];
    if (!url || !type) return nil;
    return [self initWithURL:url contentType:type size:[coder decodeCGSizeForKey:@"size"]];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:_url forKey:@"url"];
    [coder encodeObject:_contentType forKey:@"contentType"];
}

- (NSUInteger)hash { return super.hash ^ _url.hash; }

- (BOOL)isEqual:(AVPlaybackUserInterfaceContentURLArtwork *)other {
    return [super isEqual:other] && same(_url, other.url) && same(_contentType, other.contentType);
}

@end

@implementation AVPlaybackUserInterfaceContentVideoProperties

+ (BOOL)supportsSecureCoding { return YES; }

- (instancetype)initWithPresentationSize:(CGSize)presentationSize {
    if ((self = [super init])) _presentationSize = presentationSize;
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder { return [self initWithPresentationSize:[coder decodeCGSizeForKey:@"presentationSize"]]; }
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeCGSize:_presentationSize forKey:@"presentationSize"]; }
- (id)copyWithZone:(NSZone *)zone { return self; }
- (NSUInteger)hash { return @(_presentationSize.width).hash ^ @(_presentationSize.height).hash << 1; }

- (BOOL)isEqual:(AVPlaybackUserInterfaceContentVideoProperties *)other {
    return [other isKindOfClass:AVPlaybackUserInterfaceContentVideoProperties.class] && CGSizeEqualToSize(_presentationSize, other.presentationSize);
}

@end

/// What metadata and its template have in common.
@protocol ContentDescription <NSObject>
@property (nonatomic, readonly, copy) AVPlaybackUserInterfaceContentVideoProperties *videoProperties;
@property (nonatomic, readonly, copy) NSString *title;
@property (nonatomic, readonly, copy) NSString *subtitle;
@property (nonatomic, readonly, copy) NSArray<AVPlaybackUserInterfaceContentArtwork *> *artworkRepresentations;
@end

static BOOL sameContent(id<ContentDescription> a, id<ContentDescription> b) {
    return same(a.videoProperties, b.videoProperties) && same(a.title, b.title) && same(a.subtitle, b.subtitle)
        && same(a.artworkRepresentations, b.artworkRepresentations);
}

static void encodeContent(id<ContentDescription> content, NSCoder *coder) {
    [coder encodeObject:content.videoProperties forKey:@"videoProperties"];
    [coder encodeObject:content.title forKey:@"title"];
    [coder encodeObject:content.subtitle forKey:@"subtitle"];
    [coder encodeObject:content.artworkRepresentations forKey:@"artworkRepresentations"];
}

static NSArray<AVPlaybackUserInterfaceContentArtwork *> *decodeArtwork(NSCoder *coder) {
    return [coder decodeArrayOfObjectsOfClass:AVPlaybackUserInterfaceContentArtwork.class forKey:@"artworkRepresentations"] ?: @[];
}

@interface AVPlaybackUserInterfaceContentMetadataTemplate () <ContentDescription>
@end

@interface AVPlaybackUserInterfaceContentMetadata () <ContentDescription>
@end

@implementation AVPlaybackUserInterfaceContentMetadataTemplate

+ (BOOL)supportsSecureCoding { return YES; }

- (instancetype)init {
    if ((self = [super init])) _artworkRepresentations = @[];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _videoProperties = [coder decodeObjectOfClass:AVPlaybackUserInterfaceContentVideoProperties.class forKey:@"videoProperties"];
        _title = [coder decodeObjectOfClass:NSString.class forKey:@"title"];
        _subtitle = [coder decodeObjectOfClass:NSString.class forKey:@"subtitle"];
        _artworkRepresentations = decodeArtwork(coder);
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder { encodeContent(self, coder); }

- (id)copyWithZone:(NSZone *)zone {
    AVPlaybackUserInterfaceContentMetadataTemplate *copy = [[self.class allocWithZone:zone] init];
    copy.videoProperties = _videoProperties;
    copy.title = _title;
    copy.subtitle = _subtitle;
    copy.artworkRepresentations = _artworkRepresentations;
    return copy;
}

- (NSUInteger)hash { return _title.hash ^ _subtitle.hash << 1; }

- (BOOL)isEqual:(id)other {
    return [other isKindOfClass:AVPlaybackUserInterfaceContentMetadataTemplate.class] && sameContent(self, other);
}

@end

@implementation AVPlaybackUserInterfaceContentMetadata

+ (BOOL)supportsSecureCoding { return YES; }

- (instancetype)initWithVideoProperties:(AVPlaybackUserInterfaceContentVideoProperties *)videoProperties title:(NSString *)title
                               subtitle:(NSString *)subtitle artworkRepresentations:(NSArray<AVPlaybackUserInterfaceContentArtwork *> *)artworkRepresentations {
    if ((self = [super init])) {
        _videoProperties = [videoProperties copy];
        _title = [title copy];
        _subtitle = [subtitle copy];
        _artworkRepresentations = [artworkRepresentations copy];
    }
    return self;
}

- (instancetype)initWithTemplate:(AVPlaybackUserInterfaceContentMetadataTemplate *)metadataTemplate {
    return [self initWithVideoProperties:metadataTemplate.videoProperties title:metadataTemplate.title subtitle:metadataTemplate.subtitle
                  artworkRepresentations:metadataTemplate.artworkRepresentations ?: @[]];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithVideoProperties:[coder decodeObjectOfClass:AVPlaybackUserInterfaceContentVideoProperties.class forKey:@"videoProperties"]
                                   title:[coder decodeObjectOfClass:NSString.class forKey:@"title"]
                                subtitle:[coder decodeObjectOfClass:NSString.class forKey:@"subtitle"]
                  artworkRepresentations:decodeArtwork(coder)];
}

- (void)encodeWithCoder:(NSCoder *)coder { encodeContent(self, coder); }
- (id)copyWithZone:(NSZone *)zone { return self; }
- (NSUInteger)hash { return _title.hash ^ _subtitle.hash << 1; }

- (BOOL)isEqual:(id)other {
    return [other isKindOfClass:AVPlaybackUserInterfaceContentMetadata.class] && sameContent(self, other);
}

@end

@implementation AVPlaybackUserInterfacePlaybackPosition

+ (BOOL)supportsSecureCoding { return YES; }

- (instancetype)initWithPosition:(CMTime)position hostTime:(CMTime)hostTime rate:(float)rate {
    if ((self = [super init])) {
        _position = position;
        _hostTime = hostTime;
        _rate = rate;
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithPosition:[coder decodeCMTimeForKey:@"position"] hostTime:[coder decodeCMTimeForKey:@"hostTime"]
                             rate:[coder decodeFloatForKey:@"rate"]];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeCMTime:_position forKey:@"position"];
    [coder encodeCMTime:_hostTime forKey:@"hostTime"];
    [coder encodeFloat:_rate forKey:@"rate"];
}

- (id)copyWithZone:(NSZone *)zone { return self; }
- (NSUInteger)hash { return hashOfTime(_position) ^ hashOfTime(_hostTime) << 1; }

- (BOOL)isEqual:(AVPlaybackUserInterfacePlaybackPosition *)other {
    if (![other isKindOfClass:AVPlaybackUserInterfacePlaybackPosition.class]) return NO;
    return sameTime(_position, other.position) && sameTime(_hostTime, other.hostTime) && _rate == other.rate;
}

@end

#endif
