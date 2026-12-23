#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INCallDestinationType : NSInteger;
typedef enum INCallDestinationType INCallDestinationType;

/// Whom to call.
enum API_AVAILABLE(ios(11.0), macos(12.0), watchos(4.0)) API_UNAVAILABLE(tvos) INCallDestinationType : NSInteger {
    /// It isn't known.
    INCallDestinationTypeUnknown = 0,
    /// Normal.
    INCallDestinationTypeNormal,
    /// Emergency.
    INCallDestinationTypeEmergency,
    /// Voicemail.
    INCallDestinationTypeVoicemail,
    /// Redial.
    INCallDestinationTypeRedial,
    /// Call back.
    INCallDestinationTypeCallBack API_AVAILABLE(ios(13.0), watchos(6.0)),
    /// Normal destination.
    INCallDestinationTypeNormalDestination API_DEPRECATED("No longer supported.", ios(11.0, 11.0), watchos(4.0, 4.0), macos(10.13, 10.13), tvos(13.4, 13.4)) = 1,
    /// Emergency destination.
    INCallDestinationTypeEmergencyDestination API_DEPRECATED("No longer supported.", ios(11.0, 11.0), watchos(4.0, 4.0), macos(10.13, 10.13), tvos(13.4, 13.4)) = 2,
    /// Voicemail destination.
    INCallDestinationTypeVoicemailDestination API_DEPRECATED("No longer supported.", ios(11.0, 11.0), watchos(4.0, 4.0), macos(10.13, 10.13), tvos(13.4, 13.4)) = 3,
    /// Redial destination.
    INCallDestinationTypeRedialDestination API_DEPRECATED("No longer supported.", ios(11.0, 11.0), watchos(4.0, 4.0), macos(10.13, 10.13), tvos(13.4, 13.4)) = 4
};

#ifdef __cplusplus
}
#endif
