#pragma once
#include <os/availability.h>
#import <Foundation/NSError.h>

#ifdef __cplusplus
extern "C" {
#endif

static NSErrorDomain CoreHapticsErrorDomain = @"com.apple.CoreHaptics";
enum CHHapticErrorCode : NSInteger;
typedef enum CHHapticErrorCode CHHapticErrorCode;

enum __attribute__((ns_error_domain(CoreHapticsErrorDomain))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0)) CHHapticErrorCode : NSInteger {
    CHHapticErrorCodeEngineNotRunning = -4805,
    CHHapticErrorCodeOperationNotPermitted = -4806,
    CHHapticErrorCodeEngineStartTimeout = -4808,
    CHHapticErrorCodeNotSupported = -4809,
    CHHapticErrorCodeServerInitFailed = -4810,
    CHHapticErrorCodeServerInterrupted = -4811,
    CHHapticErrorCodeInvalidPatternPlayer = -4812,
    CHHapticErrorCodeInvalidPatternData = -4813,
    CHHapticErrorCodeInvalidPatternDictionary = -4814,
    CHHapticErrorCodeInvalidAudioSession = -4815,
    CHHapticErrorCodeInvalidEngineParameter = -4816,
    CHHapticErrorCodeInvalidParameterType = -4820,
    CHHapticErrorCodeInvalidEventType = -4821,
    CHHapticErrorCodeInvalidEventTime = -4822,
    CHHapticErrorCodeInvalidEventDuration = -4823,
    CHHapticErrorCodeInvalidAudioResource = -4824,
    CHHapticErrorCodeResourceNotAvailable = -4825,
    CHHapticErrorCodeBadEventEntry = -4830,
    CHHapticErrorCodeBadParameterEntry = -4831,
    CHHapticErrorCodeInvalidTime = -4840,
    CHHapticErrorCodeFileNotFound = -4851,
    CHHapticErrorCodeInsufficientPower = -4897,
    CHHapticErrorCodeUnknownError = -4898,
    CHHapticErrorCodeMemoryError = -4899
};

#ifdef __cplusplus
}
#endif
