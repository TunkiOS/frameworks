#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioSessionTypes.h>

typedef NSString *AVAudioSessionLocation __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const AVAudioSessionLocation _Nonnull AVAudioSessionLocationUpper API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
__attribute__((visibility("default"))) extern const AVAudioSessionLocation _Nonnull AVAudioSessionLocationLower API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
typedef NSString *AVAudioSessionOrientation __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const AVAudioSessionOrientation _Nonnull AVAudioSessionOrientationTop API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
__attribute__((visibility("default"))) extern const AVAudioSessionOrientation _Nonnull AVAudioSessionOrientationBottom API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
__attribute__((visibility("default"))) extern const AVAudioSessionOrientation _Nonnull AVAudioSessionOrientationFront API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
__attribute__((visibility("default"))) extern const AVAudioSessionOrientation _Nonnull AVAudioSessionOrientationBack API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
__attribute__((visibility("default"))) extern const AVAudioSessionOrientation _Nonnull AVAudioSessionOrientationLeft API_AVAILABLE(ios(8.0), watchos(2.0), tvos(9.0));
__attribute__((visibility("default"))) extern const AVAudioSessionOrientation _Nonnull AVAudioSessionOrientationRight API_AVAILABLE(ios(8.0), watchos(2.0), tvos(9.0));
typedef NSString *AVAudioSessionPolarPattern __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const AVAudioSessionPolarPattern _Nonnull AVAudioSessionPolarPatternOmnidirectional API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
__attribute__((visibility("default"))) extern const AVAudioSessionPolarPattern _Nonnull AVAudioSessionPolarPatternCardioid API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
__attribute__((visibility("default"))) extern const AVAudioSessionPolarPattern _Nonnull AVAudioSessionPolarPatternSubcardioid API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
__attribute__((visibility("default"))) extern const AVAudioSessionPolarPattern AVAudioSessionPolarPatternStereo API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos, macos);

API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos)
@interface AVAudioSessionChannelDescription : NSObject {
@private
    void *_impl;
}
@property (nonnull, readonly, nonatomic) NSString *channelName API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (nonnull, readonly, nonatomic) NSString *owningPortUID API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly, nonatomic) NSUInteger channelNumber API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly, nonatomic) AudioChannelLabel channelLabel API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@end

API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos)
@interface AVAudioSessionDataSourceDescription : NSObject {
@private
    void *_impl;
}
@property (nonnull, readonly) NSNumber *dataSourceID API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (nonnull, readonly) NSString *dataSourceName API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly, nullable) AVAudioSessionLocation location API_AVAILABLE(ios(7.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly, nullable) AVAudioSessionOrientation orientation API_AVAILABLE(ios(7.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly, nullable) NSArray<AVAudioSessionPolarPattern> *supportedPolarPatterns API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
@property (readonly, nullable) AVAudioSessionPolarPattern selectedPolarPattern API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
@property (readonly, nullable) AVAudioSessionPolarPattern preferredPolarPattern API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
- (BOOL)setPreferredPolarPattern:(nullable AVAudioSessionPolarPattern)pattern error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
@end

/// Something a device may be able to do.
API_AVAILABLE(ios(26.0), watchos(26.0), tvos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0))
@interface AVAudioSessionCapability : NSObject
/// Whether it can.
@property (readonly, getter=isSupported, nonatomic) BOOL supported;
/// Whether it does.
@property (readonly, getter=isEnabled, nonatomic) BOOL enabled;
@end

API_AVAILABLE(ios(26.0), watchos(26.0), tvos(26.0), macCatalyst(26.0), visionos(26.0)) API_UNAVAILABLE(macos)
@interface AVAudioSessionPortExtensionBluetoothMicrophone : NSObject
@property (readonly, nonatomic, strong, nonnull) AVAudioSessionCapability *highQualityRecording;
@property (readonly, nonatomic, strong, nonnull) AVAudioSessionCapability *farFieldCapture;
@end

API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos)
@interface AVAudioSessionPortDescription : NSObject {
@private
    void *_impl;
}
@property (readonly, nonatomic) AVAudioSessionPort portType API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (nonnull, readonly, nonatomic) NSString *portName API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (nonnull, readonly, nonatomic) NSString *UID API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly) BOOL hasHardwareVoiceCallProcessing API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0)) API_UNAVAILABLE(macos);
@property (readonly, getter=isSpatialAudioEnabled) BOOL spatialAudioEnabled API_AVAILABLE(ios(15.0), tvos(15.0), watchos(8.0)) API_UNAVAILABLE(macos);
@property (readonly, nonatomic, nullable) NSArray<AVAudioSessionChannelDescription *> *channels API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly, nonatomic, nullable) NSArray<AVAudioSessionDataSourceDescription *> *dataSources API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
@property (readonly, nonatomic, nullable) AVAudioSessionDataSourceDescription *selectedDataSource API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
@property (readonly, nonatomic, nullable) AVAudioSessionDataSourceDescription *preferredDataSource API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
- (BOOL)setPreferredDataSource:(nullable AVAudioSessionDataSourceDescription *)dataSource error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
@end

@interface AVAudioSessionPortDescription(BluetoothMicrophoneExtension)
@property (readonly, nonatomic, nullable) AVAudioSessionPortExtensionBluetoothMicrophone *bluetoothMicrophoneExtension API_AVAILABLE(ios(26.0), macCatalyst(26.0), tvos(26.0), watchos(26.0), visionos(26.0)) API_UNAVAILABLE(macos);
@end

API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos)
@interface AVAudioSessionRouteDescription : NSObject {
@private
    void *_impl;
}
@property (nonnull, readonly, nonatomic) NSArray<AVAudioSessionPortDescription *> *inputs API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (nonnull, readonly, nonatomic) NSArray<AVAudioSessionPortDescription *> *outputs API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
