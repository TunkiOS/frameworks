#pragma once
#include <os/availability.h>
#import <CoreML/CoreML.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MLUpdateProgressEvent : NSInteger;
typedef enum MLUpdateProgressEvent MLUpdateProgressEvent API_AVAILABLE(macos(10.15), ios(13.0), tvos(14.0));

enum MLUpdateProgressEvent : NSInteger {
    MLUpdateProgressEventTrainingBegin = 1 << 0,
    MLUpdateProgressEventEpochEnd = 1 << 1,
    MLUpdateProgressEventMiniBatchEnd = 1 << 2
};

#ifdef __cplusplus
}
#endif
