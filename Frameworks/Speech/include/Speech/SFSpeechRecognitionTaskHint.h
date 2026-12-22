#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SFSpeechRecognitionTaskHint : NSInteger;
typedef enum SFSpeechRecognitionTaskHint SFSpeechRecognitionTaskHint;

enum API_AVAILABLE(ios(10.0), macos(10.15)) API_UNAVAILABLE(tvos) SFSpeechRecognitionTaskHint : NSInteger {
    SFSpeechRecognitionTaskHintUnspecified = 0,
    SFSpeechRecognitionTaskHintDictation = 1,
    SFSpeechRecognitionTaskHintSearch = 2,
    SFSpeechRecognitionTaskHintConfirmation = 3
};

#ifdef __cplusplus
}
#endif
