#import "Bridge.h"

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#pragma clang diagnostic ignored "-Wdeprecated-implementations"

/// The settings of a provider, which is the only class that macOS has too.
@implementation CXProviderConfiguration

- (instancetype)init {
    if ((self = [super init])) {
        _maximumCallGroups = 2;
        _maximumCallsPerCallGroup = 5;
        _includesCallsInRecents = YES;
        _supportedHandleTypes = [NSSet set];
    }
    return self;
}

- (instancetype)initWithLocalizedName:(NSString *)localizedName {
    if ((self = [self init])) _localizedName = [localizedName copy];
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    CXProviderConfiguration *copy = [[self.class alloc] init];
    copy->_localizedName = _localizedName;
    copy.ringtoneSound = _ringtoneSound;
    copy.iconTemplateImageData = _iconTemplateImageData;
    copy.maximumCallGroups = _maximumCallGroups;
    copy.maximumCallsPerCallGroup = _maximumCallsPerCallGroup;
    copy.includesCallsInRecents = _includesCallsInRecents;
    copy.supportsVideo = _supportsVideo;
    copy.supportsAudioTranslation = _supportsAudioTranslation;
    copy.supportedHandleTypes = _supportedHandleTypes;
    return copy;
}
@end
