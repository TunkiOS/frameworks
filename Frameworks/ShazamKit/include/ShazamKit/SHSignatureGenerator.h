#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <ShazamKit/SHSignature.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0))
@interface SHSignatureGenerator : NSObject
+ (void)generateSignatureFromAsset:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(SHSignature * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0)) __attribute__((swift_async_name("signature(from:)")));
- (BOOL)appendBuffer:(nonnull AVAudioPCMBuffer *)buffer atTime:(nullable AVAudioTime *)time error:(NSError * _Nullable * _Nullable)error;
- (nonnull SHSignature *)signature;
@end

#ifdef __cplusplus
}
#endif
