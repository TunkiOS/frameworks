#import "Internal.h"
#import <AVFoundation/AVFoundation.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#endif

@implementation MPNowPlayingInfoCenter {
    NSDictionary<NSString *, id> *_info;
    MPNowPlayingPlaybackState _state;
}
+ (MPNowPlayingInfoCenter *)defaultCenter {
    static MPNowPlayingInfoCenter *center;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ center = [[self alloc] initPrivately]; });
    return center;
}
- (instancetype)initPrivately { return [super init]; }
// QUIRK: there is one center, and a program can't make another. Observed on macOS 27.0, and pinned by the public tests ("now playing").
- (instancetype)init {
    [NSException raise:NSInvalidArgumentException format:@"Use +[MPNowPlayingInfoCenter defaultCenter] instead of -init."];
    return nil;
}
- (NSDictionary<NSString *, id> *)nowPlayingInfo { @synchronized(self) { return _info; } }
- (void)setNowPlayingInfo:(NSDictionary<NSString *, id> *)info {
    info = [info copy];
    MPNowPlayingPlaybackState state;
    @synchronized(self) {
        _info = info;
        state = _state;
    }
    MPShowPlaying(info, (NSInteger)state);
}
- (MPNowPlayingPlaybackState)playbackState { @synchronized(self) { return _state; } }
- (void)setPlaybackState:(MPNowPlayingPlaybackState)state {
    NSDictionary *info;
    @synchronized(self) {
        _state = state;
        info = _info;
    }
    MPShowPlaying(info, (NSInteger)state);
}
+ (NSArray<NSString *> *)supportedAnimatedArtworkKeys { return @[]; }
@end

@implementation MPMediaItemArtwork {
    CGSize _size;
    MPPicture *(^_handler)(CGSize size);
}
- (instancetype)initWithBoundsSize:(CGSize)size requestHandler:(MPPicture *(^)(CGSize))handler {
    if ((self = [super init])) {
        _size = size;
        _handler = [handler copy];
    }
    return self;
}
- (instancetype)init { return [self initWithBoundsSize:CGSizeZero requestHandler:(id _Nonnull)nil]; }
// QUIRK: the handler is asked each time, and never for a size that doesn't fit into the artwork: then it is asked for the
// whole. Observed on macOS 27.0, and pinned by the public tests ("artwork").
- (MPPicture *)imageWithSize:(CGSize)size { return _handler ? _handler(MPArtworkSize(size, _size)) : nil; }
- (CGRect)bounds { return (CGRect){CGPointZero, _size}; }
- (CGRect)imageCropRect { return self.bounds; }
@end

// The media controls of the platform show no artwork, so that nothing asks for its image or its video.
@implementation MPMediaItemAnimatedArtwork
- (instancetype)initWithArtworkID:(NSString *)identifier
       previewImageRequestHandler:(void (^)(CGSize, void (^)(MPPicture *)))previewHandler
  videoAssetFileURLRequestHandler:(void (^)(CGSize, void (^)(NSURL *)))videoHandler { return [super init]; }
@end

@implementation MPContentItem
- (instancetype)initWithIdentifier:(NSString *)identifier {
    if (!identifier) [NSException raise:NSInternalInconsistencyException format:@"A content item needs an identifier."];
    if ((self = [super init])) _identifier = [identifier copy];
    return self;
}
// QUIRK: an item that is made without an identifier has a new UUID. Observed on macOS 27.0, and pinned by the public tests ("content items").
- (instancetype)init { return [self initWithIdentifier:NSUUID.UUID.UUIDString]; }
- (NSString *)description { return [NSString stringWithFormat:@"<%@: %p id=%@ title=\"%@\">", self.class, self, self.identifier, self.title]; }
@end

@implementation MPNowPlayingInfoLanguageOption
- (instancetype)initWithType:(MPNowPlayingInfoLanguageOptionType)type languageTag:(NSString *)tag characteristics:(NSArray<NSString *> *)characteristics
                 displayName:(NSString *)name identifier:(NSString *)identifier {
    if ((self = [super init])) {
        _languageOptionType = type;
        _languageTag = [tag copy];
        _languageOptionCharacteristics = [characteristics copy];
        _displayName = [name copy];
        _identifier = [identifier copy];
    }
    return self;
}
// The automatic options are the system's own, which no program can make.
- (BOOL)isAutomaticLegibleLanguageOption { return NO; }
- (BOOL)isAutomaticAudibleLanguageOption { return NO; }
@end

@implementation MPNowPlayingInfoLanguageOptionGroup
- (instancetype)initWithLanguageOptions:(NSArray<MPNowPlayingInfoLanguageOption *> *)options
                  defaultLanguageOption:(MPNowPlayingInfoLanguageOption *)option allowEmptySelection:(BOOL)allowsNone {
    if ((self = [super init])) {
        _languageOptions = [options copy];
        _defaultLanguageOption = option;
        _allowEmptySelection = allowsNone;
    }
    return self;
}
@end

@implementation AVMediaSelectionOption (MPNowPlayingInfoLanguageOptionAdditions)
- (MPNowPlayingInfoLanguageOption *)makeNowPlayingInfoLanguageOption {
    BOOL isAudible = [self.mediaType isEqual:AVMediaTypeAudio];
    if (!isAudible && ![@[AVMediaTypeSubtitle, AVMediaTypeText, AVMediaTypeClosedCaption] containsObject:self.mediaType]) return nil;
    NSMutableArray<NSString *> *characteristics = [NSMutableArray new];
    for (NSString *characteristic in @[
        MPLanguageOptionCharacteristicIsMainProgramContent, MPLanguageOptionCharacteristicIsAuxiliaryContent,
        MPLanguageOptionCharacteristicContainsOnlyForcedSubtitles, MPLanguageOptionCharacteristicTranscribesSpokenDialog,
        MPLanguageOptionCharacteristicDescribesMusicAndSound, MPLanguageOptionCharacteristicEasyToRead,
        MPLanguageOptionCharacteristicDescribesVideo, MPLanguageOptionCharacteristicLanguageTranslation,
        MPLanguageOptionCharacteristicDubbedTranslation, MPLanguageOptionCharacteristicVoiceOverTranslation,
    ]) if ([self hasMediaCharacteristic:characteristic]) [characteristics addObject:characteristic];
    NSString *tag = self.extendedLanguageTag ?: @"und";
    return [[MPNowPlayingInfoLanguageOption alloc] initWithType:isAudible ? MPNowPlayingInfoLanguageOptionTypeAudible : MPNowPlayingInfoLanguageOptionTypeLegible
                                                    languageTag:tag characteristics:characteristics displayName:self.displayName
                                                     identifier:[NSString stringWithFormat:@"%@ %@", tag, self.displayName]];
}
@end

@implementation AVMediaSelectionGroup (MPNowPlayingInfoLanguageOptionAdditions)
- (MPNowPlayingInfoLanguageOptionGroup *)makeNowPlayingInfoLanguageOptionGroup {
    NSMutableArray<MPNowPlayingInfoLanguageOption *> *options = [NSMutableArray new];
    MPNowPlayingInfoLanguageOption *standard = nil;
    for (AVMediaSelectionOption *option in self.options) {
        MPNowPlayingInfoLanguageOption *made = [option makeNowPlayingInfoLanguageOption];
        if (!made) continue;
        [options addObject:made];
        if ([option isEqual:self.defaultOption]) standard = made;
    }
    return [[MPNowPlayingInfoLanguageOptionGroup alloc] initWithLanguageOptions:options defaultLanguageOption:standard
                                                            allowEmptySelection:self.allowsEmptySelection];
}
@end
