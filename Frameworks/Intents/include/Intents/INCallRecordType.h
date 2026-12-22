#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INCallRecordType : NSInteger;
typedef enum INCallRecordType INCallRecordType;

enum API_AVAILABLE(ios(10.0), macos(12.0), watchos(3.2)) API_UNAVAILABLE(tvos) INCallRecordType : NSInteger {
    INCallRecordTypeUnknown = 0,
    INCallRecordTypeOutgoing,
    INCallRecordTypeMissed,
    INCallRecordTypeReceived,
    INCallRecordTypeLatest API_AVAILABLE(ios(11.0), watchos(4.0)),
    INCallRecordTypeVoicemail API_AVAILABLE(ios(11.0), watchos(4.0)),
    INCallRecordTypeRinging API_AVAILABLE(ios(13.0), watchos(6.0)),
    INCallRecordTypeInProgress API_AVAILABLE(ios(13.0), watchos(6.0)),
    INCallRecordTypeOnHold API_AVAILABLE(ios(13.0), watchos(6.0))
};

#ifdef __cplusplus
}
#endif
