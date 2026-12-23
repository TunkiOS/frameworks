#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioSessionTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAudioApplicationRecordPermission : NSInteger;
typedef enum AVAudioApplicationRecordPermission AVAudioApplicationRecordPermission;

/// Whether the program may use the microphone.
enum __attribute__((swift_name("AVAudioApplication.recordPermission"))) AVAudioApplicationRecordPermission : NSInteger {
    /// Nobody was asked yet.
    AVAudioApplicationRecordPermissionUndetermined = 'undt',
    /// It was refused.
    AVAudioApplicationRecordPermissionDenied = 'deny',
    /// It was allowed.
    AVAudioApplicationRecordPermissionGranted = 'grnt'
};
enum __attribute__((enum_extensibility(open))) AVAudioApplicationMicrophoneInjectionPermission : NSInteger;
typedef enum AVAudioApplicationMicrophoneInjectionPermission AVAudioApplicationMicrophoneInjectionPermission;

/// Whether the program may add sound to what a microphone of another program hears.
enum __attribute__((swift_name("AVAudioApplication.MicrophoneInjectionPermission"))) AVAudioApplicationMicrophoneInjectionPermission : NSInteger {
    /// The system doesn't offer it.
    AVAudioApplicationMicrophoneInjectionPermissionServiceDisabled = 'srds',
    /// Nobody was asked yet.
    AVAudioApplicationMicrophoneInjectionPermissionUndetermined = 'undt',
    /// It was refused.
    AVAudioApplicationMicrophoneInjectionPermissionDenied = 'deny',
    /// It was allowed.
    AVAudioApplicationMicrophoneInjectionPermissionGranted = 'grnt'
};
/// Sent when the program's input is muted or heard again.
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioApplicationInputMuteStateChangeNotification API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0), macos(14.0), visionos(26.0)) __attribute__((swift_name("AVAudioApplication.inputMuteStateChangeNotification")));
/// Whether the input is muted now, in that notification.
__attribute__((visibility("default"))) extern NSString *const AVAudioApplicationMuteStateKey API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0), macos(14.0), visionos(26.0)) __attribute__((swift_name("AVAudioApplication.muteStateKey")));

/// What a program as a whole may do with sound.
API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0), macos(14.0))
@interface AVAudioApplication : NSObject
/// The one of this program.
@property (nonnull, readonly, class) AVAudioApplication *sharedInstance NS_SWIFT_NAME(shared) __attribute__((swift_name("shared")));
/// Not for use: there is one already.
- (nonnull instancetype)init __attribute__((unavailable));
/// Mutes what the program hears, or stops muting it. The program's handler does the work and may refuse.
- (BOOL)setInputMuted:(BOOL)muted error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0), macos(14.0), visionos(26.0));
/// Whether the program's input is muted.
@property (readonly, getter=isInputMuted, nonatomic) BOOL inputMuted API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0), visionos(26.0));
/// Sets what mutes the program's input. It gets the wanted state, and says whether it did it.
- (BOOL)setInputMuteStateChangeHandler:(BOOL (^ _Nullable)(BOOL))inputMuteHandler error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst, visionos);
/// Whether the program may record. Here it may if there is a microphone.
@property (readonly) AVAudioApplicationRecordPermission recordPermission API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
/// Asks to record, and hands over the answer.
+ (void)requestRecordPermissionWithCompletionHandler:(nonnull void (^)(BOOL))response API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0), macos(14.0));
/// Whether the program may add sound to a microphone. It isn't offered here.
@property (readonly) AVAudioApplicationMicrophoneInjectionPermission microphoneInjectionPermission API_AVAILABLE(ios(18.2), visionos(2.2)) API_UNAVAILABLE(macos, tvos, watchos);
/// Asks to add sound to a microphone, and hands over the answer.
+ (void)requestMicrophoneInjectionPermissionWithCompletionHandler:(nonnull void (^)(AVAudioApplicationMicrophoneInjectionPermission))response API_AVAILABLE(ios(18.2), visionos(2.2)) API_UNAVAILABLE(tvos, watchos, macos);
@end

#ifdef __cplusplus
}
#endif
