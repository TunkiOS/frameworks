#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioSessionTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAudioApplicationRecordPermission : NSInteger;
typedef enum AVAudioApplicationRecordPermission AVAudioApplicationRecordPermission;

enum __attribute__((swift_name("AVAudioApplication.recordPermission"))) AVAudioApplicationRecordPermission : NSInteger {
    AVAudioApplicationRecordPermissionUndetermined = 'undt',
    AVAudioApplicationRecordPermissionDenied = 'deny',
    AVAudioApplicationRecordPermissionGranted = 'grnt'
};
enum __attribute__((enum_extensibility(open))) AVAudioApplicationMicrophoneInjectionPermission : NSInteger;
typedef enum AVAudioApplicationMicrophoneInjectionPermission AVAudioApplicationMicrophoneInjectionPermission;

enum __attribute__((swift_name("AVAudioApplication.MicrophoneInjectionPermission"))) AVAudioApplicationMicrophoneInjectionPermission : NSInteger {
    AVAudioApplicationMicrophoneInjectionPermissionServiceDisabled = 'srds',
    AVAudioApplicationMicrophoneInjectionPermissionUndetermined = 'undt',
    AVAudioApplicationMicrophoneInjectionPermissionDenied = 'deny',
    AVAudioApplicationMicrophoneInjectionPermissionGranted = 'grnt'
};
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioApplicationInputMuteStateChangeNotification API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0), macos(14.0), visionos(26.0)) __attribute__((swift_name("AVAudioApplication.inputMuteStateChangeNotification")));
__attribute__((visibility("default"))) extern NSString *const AVAudioApplicationMuteStateKey API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0), macos(14.0), visionos(26.0)) __attribute__((swift_name("AVAudioApplication.muteStateKey")));

API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0), macos(14.0))
@interface AVAudioApplication : NSObject
@property (readonly, class) AVAudioApplication *sharedInstance NS_SWIFT_NAME(shared) __attribute__((swift_name("shared")));
- (nonnull instancetype)init __attribute__((unavailable));
- (BOOL)setInputMuted:(BOOL)muted error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0), macos(14.0), visionos(26.0));
@property (readonly, getter=isInputMuted, nonatomic) BOOL inputMuted API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0), visionos(26.0));
- (BOOL)setInputMuteStateChangeHandler:(BOOL (^ _Nullable)(BOOL))inputMuteHandler error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst, visionos);
@property (readonly) AVAudioApplicationRecordPermission recordPermission API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
+ (void)requestRecordPermissionWithCompletionHandler:(nonnull void (^)(BOOL))response API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0), macos(14.0));
@property (readonly) AVAudioApplicationMicrophoneInjectionPermission microphoneInjectionPermission API_AVAILABLE(ios(18.2), visionos(2.2)) API_UNAVAILABLE(macos, tvos, watchos);
+ (void)requestMicrophoneInjectionPermissionWithCompletionHandler:(nonnull void (^)(AVAudioApplicationMicrophoneInjectionPermission))response API_AVAILABLE(ios(18.2), visionos(2.2)) API_UNAVAILABLE(tvos, watchos, macos);
@end

#ifdef __cplusplus
}
#endif
