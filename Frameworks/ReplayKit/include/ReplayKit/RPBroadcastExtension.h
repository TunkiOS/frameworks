#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <AppKit/AppKit.h>
#import <ReplayKit/RPBroadcastConfiguration.h>

@interface NSExtensionContext(RPBroadcastExtension)
- (void)loadBroadcastingApplicationInfoWithCompletion:(nonnull void (^)(NSString * _Nonnull __strong, NSString * _Nonnull __strong, NSImage * _Nullable))handler API_DEPRECATED("No longer supported.", macos(11.0, 27.0)) API_UNAVAILABLE(ios, tvos, macCatalyst);
- (void)completeRequestWithBroadcastURL:(nonnull NSURL *)broadcastURL setupInfo:(nullable NSDictionary<NSString *,NSObject<NSCoding> *> *)setupInfo API_DEPRECATED("No longer supported.", ios(11.0, 27.0), tvos(11.0, 27.0), macos(11.0, 27.0));
@end

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(10.0, 27.0), tvos(10.0, 27.0), macos(11.0, 27.0))
@interface RPBroadcastHandler : NSObject <NSExtensionRequestHandling>
- (void)updateServiceInfo:(nonnull NSDictionary<NSString *,NSObject<NSCoding> *> *)serviceInfo;
- (void)updateBroadcastURL:(nonnull NSURL *)broadcastURL API_AVAILABLE(ios(11.0), tvos(11.0), macos(11.0));
@end

enum __attribute__((enum_extensibility(open))) RPSampleBufferType : NSInteger;
typedef enum RPSampleBufferType RPSampleBufferType API_DEPRECATED("No longer supported.", ios(10.0, 27.0), tvos(10.0, 27.0), macos(11.0, 27.0));

enum RPSampleBufferType : NSInteger {
    RPSampleBufferTypeVideo = 1,
    RPSampleBufferTypeAudioApp,
    RPSampleBufferTypeAudioMic
};
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), tvos(11.0, 27.0), macos(11.0, 27.0)) extern NSString *const _Nonnull RPVideoSampleOrientationKey;
API_DEPRECATED("No longer supported.", ios(11.2, 27.0), macos(11.0, 27.0)) API_UNAVAILABLE(tvos) extern NSString *const _Nonnull RPApplicationInfoBundleIdentifierKey;

API_DEPRECATED("No longer supported.", ios(10.0, 27.0), tvos(10.0, 27.0), macos(11.0, 27.0))
@interface RPBroadcastSampleHandler : RPBroadcastHandler
- (void)broadcastStartedWithSetupInfo:(nullable NSDictionary<NSString *,NSObject *> *)setupInfo;
- (void)broadcastPaused;
- (void)broadcastResumed;
- (void)broadcastFinished;
- (void)broadcastAnnotatedWithApplicationInfo:(nonnull NSDictionary *)applicationInfo API_AVAILABLE(ios(11.2)) API_UNAVAILABLE(tvos);
- (void)processSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer withType:(RPSampleBufferType)sampleBufferType;
- (void)finishBroadcastWithError:(nonnull NSError *)error;
@end

#ifdef __cplusplus
}
#endif
