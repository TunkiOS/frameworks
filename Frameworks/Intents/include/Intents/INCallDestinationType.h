#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INCallDestinationType : NSInteger;
typedef enum INCallDestinationType INCallDestinationType;

enum API_AVAILABLE(ios(11.0), macos(12.0), watchos(4.0)) API_UNAVAILABLE(tvos) INCallDestinationType : NSInteger {
    INCallDestinationTypeUnknown = 0,
    INCallDestinationTypeNormal,
    INCallDestinationTypeEmergency,
    INCallDestinationTypeVoicemail,
    INCallDestinationTypeRedial,
    INCallDestinationTypeCallBack API_AVAILABLE(ios(13.0), watchos(6.0)),
    INCallDestinationTypeNormalDestination API_DEPRECATED("No longer supported.", ios(11.0, 11.0), watchos(4.0, 4.0), macos(10.13, 10.13), tvos(13.4, 13.4)) = 1,
    INCallDestinationTypeEmergencyDestination API_DEPRECATED("No longer supported.", ios(11.0, 11.0), watchos(4.0, 4.0), macos(10.13, 10.13), tvos(13.4, 13.4)) = 2,
    INCallDestinationTypeVoicemailDestination API_DEPRECATED("No longer supported.", ios(11.0, 11.0), watchos(4.0, 4.0), macos(10.13, 10.13), tvos(13.4, 13.4)) = 3,
    INCallDestinationTypeRedialDestination API_DEPRECATED("No longer supported.", ios(11.0, 11.0), watchos(4.0, 4.0), macos(10.13, 10.13), tvos(13.4, 13.4)) = 4
};

#ifdef __cplusplus
}
#endif
