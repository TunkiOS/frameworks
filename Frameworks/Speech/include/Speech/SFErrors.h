#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const NSErrorDomain _Nonnull SFSpeechErrorDomain API_AVAILABLE(macos(14), ios(17), tvos(18));
enum SFSpeechErrorCode : NSInteger;
typedef enum SFSpeechErrorCode SFSpeechErrorCode;

enum __attribute__((ns_error_domain(SFSpeechErrorDomain))) API_AVAILABLE(macos(14), ios(17), tvos(18)) SFSpeechErrorCode : NSInteger {
    SFSpeechErrorCodeInternalServiceError = 1,
    SFSpeechErrorCodeAudioReadFailed = 2,
    SFSpeechErrorCodeUndefinedTemplateClassName = 7,
    SFSpeechErrorCodeMalformedSupplementalModel = 8,
    SFSpeechErrorCodeTimeout = 12,
    SFSpeechErrorCodeMissingParameter = 13
};

#ifdef __cplusplus
}
#endif
