#import "Speeds.h"
#include <TargetConditionals.h>

__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"QuartzCore\"");
#if TARGET_OS_OSX
__asm__(".linker_option \"-framework\", \"AppKit\"");
#else
__asm__(".linker_option \"-framework\", \"UIKit\"");
__asm__(".linker_option \"-framework\", \"UniformTypeIdentifiers\"");
#endif

@implementation AVPlaybackSpeed

+ (NSArray<AVPlaybackSpeed *> *)systemDefaultSpeeds {
    static NSArray *speeds;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        speeds = @[
            [[self alloc] initWithRate:2 localizedName:@"Double"], [[self alloc] initWithRate:1.5 localizedName:@"Faster"],
            [[self alloc] initWithRate:1.25 localizedName:@"Fast"], [[self alloc] initWithRate:1 localizedName:@"Normal"],
            [[self alloc] initWithRate:0.5 localizedName:@"Half"]
        ];
    });
    return speeds;
}

- (instancetype)initWithRate:(float)rate localizedName:(NSString *)localizedName {
    if ((self = [super init])) {
        _rate = rate;
        _localizedName = [localizedName copy];
    }
    return self;
}

- (NSString *)localizedNumericName {
    NSNumberFormatter *formatter = [NSNumberFormatter new];
    formatter.numberStyle = NSNumberFormatterDecimalStyle;
    formatter.maximumFractionDigits = 2;
    // QUIRK: a rate below a hundredth, even a negative one, has the name 0.01×. Observed with 0 and -1 on macOS 27.0. Pinned by
    // speeds() in Tests/main.swift.
    return [[formatter stringFromNumber:@(MAX(_rate, 0.01f))] stringByAppendingString:@"×"];
}

- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p> [%f, %@, %@]", self.class, self, _rate, self.localizedNumericName, _localizedName];
}

@end

@implementation AVKitSpeedChoice

- (instancetype)init {
    if ((self = [super init])) self.speeds = AVPlaybackSpeed.systemDefaultSpeeds;
    return self;
}

- (void)setSpeeds:(NSArray<AVPlaybackSpeed *> *)speeds {
    _speeds = [speeds copy];
    if (_selected && [_speeds containsObject:_selected]) return;
    _selected = _speeds.firstObject;
    for (AVPlaybackSpeed *speed in _speeds) {
        if (speed.rate == 1) _selected = speed;
    }
}

- (void)select:(AVPlaybackSpeed *)speed player:(AVPlayer *)player {
    if (!speed || ![_speeds containsObject:speed]) return;
    _selected = speed;
    player.defaultRate = speed.rate;
    if (player.rate != 0) player.rate = speed.rate;
}

@end

NSString *AVKitTimeText(double seconds) {
    if (!isfinite(seconds) || seconds < 0 || seconds > INT_MAX) return @"--:--";
    int whole = (int)seconds;
    if (whole >= 3600) return [NSString stringWithFormat:@"%d:%02d:%02d", whole / 3600, whole / 60 % 60, whole % 60];
    return [NSString stringWithFormat:@"%d:%02d", whole / 60, whole % 60];
}
