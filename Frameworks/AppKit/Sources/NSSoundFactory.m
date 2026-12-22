#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <objc/runtime.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSSound (AppKitFactoryEntry)
+ (nullable NSSound *)_appKitSoundNamed:(NSString *)name;
@end

@implementation NSSound (NSSoundFactory)

+ (nullable NSSound *)soundNamed:(NSSoundName)name {
    return [self _appKitSoundNamed:name];
}

@end

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

static char ChannelMappingKey;

@implementation NSSound (NSDeprecated)

// The mapping is kept, nil until set; it does not change how the sound plays.
- (void)setChannelMapping:(null_unspecified NSArray *)channelMapping {
    objc_setAssociatedObject(self, &ChannelMappingKey, [channelMapping copy], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (null_unspecified NSArray *)channelMapping {
    return objc_getAssociatedObject(self, &ChannelMappingKey);
}

// QUIRK: the list is the one observed, not one made from the uniform types
// (macOS 27.0.1). Pinned by DeprecatedServicesTests.
+ (null_unspecified NSArray *)soundUnfilteredFileTypes {
    return @[@"aiff", @"AIFF", @"'AIFF'", @"aif", @"AIF", @"aifc", @"AIFC", @"wav", @"WAV", @"'WAVE'", @"snd", @"SND", @"au", @"AU",
             @"'ULAW'", @"'ALAW'", @"mp3", @"MP3", @"'Mp3 '", @"ulw", @"ULW", @"m4p", @"m4a"];
}

+ (null_unspecified NSArray *)soundUnfilteredPasteboardTypes {
    return @[@"NSSoundPboardType"];
}

@end

#pragma clang diagnostic pop

NS_ASSUME_NONNULL_END
#endif
