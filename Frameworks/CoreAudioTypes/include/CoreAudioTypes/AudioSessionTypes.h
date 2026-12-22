#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFAvailability.h>
#include <stdint.h>

typedef long AVAudioInteger;
typedef unsigned long AVAudioUInteger;
#ifdef __OBJC__
@class AVAudioSession;
#endif
typedef uint32_t AudioSessionID;

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AVAudioSessionErrorCode : AVAudioInteger;
typedef enum AVAudioSessionErrorCode AVAudioSessionErrorCode;

enum AVAudioSessionErrorCode : AVAudioInteger {
    AVAudioSessionErrorCodeNone = 0,
    AVAudioSessionErrorCodeMediaServicesFailed = 'msrv',
    AVAudioSessionErrorCodeIsBusy = '!act',
    AVAudioSessionErrorCodeIncompatibleCategory = '!cat',
    AVAudioSessionErrorCodeCannotInterruptOthers = '!int',
    AVAudioSessionErrorCodeMissingEntitlement = 0x656e743f,
    AVAudioSessionErrorCodeSiriIsRecording = 'siri',
    AVAudioSessionErrorCodeCannotStartPlaying = '!pla',
    AVAudioSessionErrorCodeCannotStartRecording = '!rec',
    AVAudioSessionErrorCodeBadParam = -50,
    AVAudioSessionErrorCodeInsufficientPriority = '!pri',
    AVAudioSessionErrorCodeResourceNotAvailable = '!res',
    AVAudioSessionErrorCodeUnspecified = 'what',
    AVAudioSessionErrorCodeExpiredSession = '!ses',
    AVAudioSessionErrorCodeSessionNotActive = 'inac'
};
#else
typedef AVAudioInteger AVAudioSessionErrorCode;

enum {
    AVAudioSessionErrorCodeNone = 0,
    AVAudioSessionErrorCodeMediaServicesFailed = 'msrv',
    AVAudioSessionErrorCodeIsBusy = '!act',
    AVAudioSessionErrorCodeIncompatibleCategory = '!cat',
    AVAudioSessionErrorCodeCannotInterruptOthers = '!int',
    AVAudioSessionErrorCodeMissingEntitlement = 0x656e743f,
    AVAudioSessionErrorCodeSiriIsRecording = 'siri',
    AVAudioSessionErrorCodeCannotStartPlaying = '!pla',
    AVAudioSessionErrorCodeCannotStartRecording = '!rec',
    AVAudioSessionErrorCodeBadParam = -50,
    AVAudioSessionErrorCodeInsufficientPriority = '!pri',
    AVAudioSessionErrorCodeResourceNotAvailable = '!res',
    AVAudioSessionErrorCodeUnspecified = 'what',
    AVAudioSessionErrorCodeExpiredSession = '!ses',
    AVAudioSessionErrorCodeSessionNotActive = 'inac'
};
#endif

enum {
    AVAudioSessionErrorInsufficientPriority API_DEPRECATED("No longer supported.", ios(7.0, 12.0)) API_UNAVAILABLE(macos) = AVAudioSessionErrorCodeInsufficientPriority
};

#ifdef __cplusplus
}
#endif
