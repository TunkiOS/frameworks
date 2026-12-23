#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFAudio/AVFAudio.h>
#import <AVFoundation/AVCaptureDevice.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(tvos(17.0)) API_UNAVAILABLE(macos, macCatalyst, ios, watchos)
@interface AVContinuityDevice : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) NSUUID * _Nonnull connectionID;
@property (readonly, getter=isConnected, nonatomic) BOOL connected;
@property (readonly, nonatomic) NSArray<AVCaptureDevice *> * _Nonnull videoDevices;
@property (readonly, nonatomic) NSArray<AVAudioSessionPortDescription *> * _Nonnull audioSessionInputs;
@end

#ifdef __cplusplus
}
#endif
