#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INOutgoingMessageType : NSInteger;
typedef enum INOutgoingMessageType INOutgoingMessageType;

enum API_AVAILABLE(ios(14.0), macos(12.0), watchos(7.0)) API_UNAVAILABLE(tvos) INOutgoingMessageType : NSInteger {
    INOutgoingMessageTypeUnknown = 0,
    INOutgoingMessageTypeOutgoingMessageText,
    INOutgoingMessageTypeOutgoingMessageAudio
};

#ifdef __cplusplus
}
#endif
