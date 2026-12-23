#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioSessionTypes.h>

/// Where on a device a microphone or speaker is.
typedef NSString *AVAudioSessionLocation __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

/// At the top of the device.
__attribute__((visibility("default"))) extern const AVAudioSessionLocation _Nonnull AVAudioSessionLocationUpper API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
/// At the bottom of the device.
__attribute__((visibility("default"))) extern const AVAudioSessionLocation _Nonnull AVAudioSessionLocationLower API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
/// Which way a microphone or speaker points.
typedef NSString *AVAudioSessionOrientation __attribute__((swift_wrapper(enum)));
/// Up.
__attribute__((visibility("default"))) extern const AVAudioSessionOrientation _Nonnull AVAudioSessionOrientationTop API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
/// Down.
__attribute__((visibility("default"))) extern const AVAudioSessionOrientation _Nonnull AVAudioSessionOrientationBottom API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
/// To the side of the screen.
__attribute__((visibility("default"))) extern const AVAudioSessionOrientation _Nonnull AVAudioSessionOrientationFront API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
/// Away from the screen.
__attribute__((visibility("default"))) extern const AVAudioSessionOrientation _Nonnull AVAudioSessionOrientationBack API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
/// To the left.
__attribute__((visibility("default"))) extern const AVAudioSessionOrientation _Nonnull AVAudioSessionOrientationLeft API_AVAILABLE(ios(8.0), watchos(2.0), tvos(9.0));
/// To the right.
__attribute__((visibility("default"))) extern const AVAudioSessionOrientation _Nonnull AVAudioSessionOrientationRight API_AVAILABLE(ios(8.0), watchos(2.0), tvos(9.0));
/// From where a microphone takes sound.
typedef NSString *AVAudioSessionPolarPattern __attribute__((swift_wrapper(enum)));
/// From all around.
__attribute__((visibility("default"))) extern const AVAudioSessionPolarPattern _Nonnull AVAudioSessionPolarPatternOmnidirectional API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
/// Mostly from the front.
__attribute__((visibility("default"))) extern const AVAudioSessionPolarPattern _Nonnull AVAudioSessionPolarPatternCardioid API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
/// More from the front than from behind.
__attribute__((visibility("default"))) extern const AVAudioSessionPolarPattern _Nonnull AVAudioSessionPolarPatternSubcardioid API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0));
/// From the left and the right, in two channels.
__attribute__((visibility("default"))) extern const AVAudioSessionPolarPattern AVAudioSessionPolarPatternStereo API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos, macos);

/// One channel of a device.
API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos)
@interface AVAudioSessionChannelDescription : NSObject {
@private
    void *_impl;
}
/// The name to show.
@property (nonnull, readonly, nonatomic) NSString *channelName API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// The `UID` of the device.
@property (nonnull, readonly, nonatomic) NSString *owningPortUID API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// Which of the device's channels it is, from 1.
@property (readonly, nonatomic) NSUInteger channelNumber API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// Where in the room the channel belongs.
@property (readonly, nonatomic) AudioChannelLabel channelLabel API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@end

/// One of the microphones or speakers of a device.
API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos)
@interface AVAudioSessionDataSourceDescription : NSObject {
@private
    void *_impl;
}
/// What tells it from the device's others.
@property (nonnull, readonly) NSNumber *dataSourceID API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// The name to show.
@property (nonnull, readonly) NSString *dataSourceName API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// Where on the device it is.
@property (readonly, nullable) AVAudioSessionLocation location API_AVAILABLE(ios(7.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// Which way it points.
@property (readonly, nullable) AVAudioSessionOrientation orientation API_AVAILABLE(ios(7.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// From where it can take sound.
@property (readonly, nullable) NSArray<AVAudioSessionPolarPattern> *supportedPolarPatterns API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
/// From where it takes sound.
@property (readonly, nullable) AVAudioSessionPolarPattern selectedPolarPattern API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
/// From where the app wants it to take sound.
@property (readonly, nullable) AVAudioSessionPolarPattern preferredPolarPattern API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
/// Sets from where it should take sound.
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

/// What a Bluetooth microphone may be able to do.
API_AVAILABLE(ios(26.0), watchos(26.0), tvos(26.0), macCatalyst(26.0), visionos(26.0)) API_UNAVAILABLE(macos)
@interface AVAudioSessionPortExtensionBluetoothMicrophone : NSObject
/// Recording in a higher quality than calls have.
@property (readonly, nonatomic, strong, nonnull) AVAudioSessionCapability *highQualityRecording;
/// Recording somebody who is further away.
@property (readonly, nonatomic, strong, nonnull) AVAudioSessionCapability *farFieldCapture;
@end

/// A device that records or plays.
API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos)
@interface AVAudioSessionPortDescription : NSObject {
@private
    void *_impl;
}
/// What kind of device it is.
@property (readonly, nonatomic) AVAudioSessionPort portType API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// The name to show.
@property (nonnull, readonly, nonatomic) NSString *portName API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// What tells the device from others.
@property (nonnull, readonly, nonatomic) NSString *UID API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// Whether the device itself prepares voices for calls.
@property (readonly) BOOL hasHardwareVoiceCallProcessing API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0)) API_UNAVAILABLE(macos);
/// Whether sound is played so that it comes from all around.
@property (readonly, getter=isSpatialAudioEnabled) BOOL spatialAudioEnabled API_AVAILABLE(ios(15.0), tvos(15.0), watchos(8.0)) API_UNAVAILABLE(macos);
/// The channels.
@property (readonly, nonatomic, nullable) NSArray<AVAudioSessionChannelDescription *> *channels API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// The microphones or speakers, if there is a choice.
@property (readonly, nonatomic, nullable) NSArray<AVAudioSessionDataSourceDescription *> *dataSources API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
/// The one in use.
@property (readonly, nonatomic, nullable) AVAudioSessionDataSourceDescription *selectedDataSource API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
/// The one that the app chose.
@property (readonly, nonatomic, nullable) AVAudioSessionDataSourceDescription *preferredDataSource API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
/// Chooses one of them, or nil for the system's choice.
- (BOOL)setPreferredDataSource:(nullable AVAudioSessionDataSourceDescription *)dataSource error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
@end

/// More about a Bluetooth microphone.
@interface AVAudioSessionPortDescription(BluetoothMicrophoneExtension)
/// What it can do, or nil if it isn't one.
@property (readonly, nonatomic, nullable) AVAudioSessionPortExtensionBluetoothMicrophone *bluetoothMicrophoneExtension API_AVAILABLE(ios(26.0), macCatalyst(26.0), tvos(26.0), watchos(26.0), visionos(26.0)) API_UNAVAILABLE(macos);
@end

/// The devices that an app records from and plays through.
API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos)
@interface AVAudioSessionRouteDescription : NSObject {
@private
    void *_impl;
}
/// The devices that it records from.
@property (nonnull, readonly, nonatomic) NSArray<AVAudioSessionPortDescription *> *inputs API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// The devices that it plays through.
@property (nonnull, readonly, nonatomic) NSArray<AVAudioSessionPortDescription *> *outputs API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
