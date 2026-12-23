#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The name of a request to start audio call.
__attribute__((visibility("default"))) extern NSString *const INStartAudioCallIntentIdentifier API_DEPRECATED("No longer supported.", ios(10.0, 13.0), watchos(3.2, 6.0)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to start video call.
__attribute__((visibility("default"))) extern NSString *const INStartVideoCallIntentIdentifier API_DEPRECATED("No longer supported.", ios(10.0, 13.0), watchos(3.2, 6.0)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to search call history.
__attribute__((visibility("default"))) extern NSString *const INSearchCallHistoryIntentIdentifier API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to start call.
__attribute__((visibility("default"))) extern NSString *const INStartCallIntentIdentifier API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to answer call.
__attribute__((visibility("default"))) extern NSString *const INAnswerCallIntentIdentifier API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2), tvos(16.2));
/// The name of a request to hang up call.
__attribute__((visibility("default"))) extern NSString *const INHangUpCallIntentIdentifier API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2), tvos(16.2));
/// The name of a request to set audio source in car.
__attribute__((visibility("default"))) extern NSString *const INSetAudioSourceInCarIntentIdentifier API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos);
/// The name of a request to set climate settings in car.
__attribute__((visibility("default"))) extern NSString *const INSetClimateSettingsInCarIntentIdentifier API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos);
/// The name of a request to set defroster settings in car.
__attribute__((visibility("default"))) extern NSString *const INSetDefrosterSettingsInCarIntentIdentifier API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos);
/// The name of a request to set seat settings in car.
__attribute__((visibility("default"))) extern NSString *const INSetSeatSettingsInCarIntentIdentifier API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos);
/// The name of a request to set profile in car.
__attribute__((visibility("default"))) extern NSString *const INSetProfileInCarIntentIdentifier API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos);
/// The name of a request to save profile in car.
__attribute__((visibility("default"))) extern NSString *const INSaveProfileInCarIntentIdentifier API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos);
/// The name of a request to start workout.
__attribute__((visibility("default"))) extern NSString *const INStartWorkoutIntentIdentifier API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to pause workout.
__attribute__((visibility("default"))) extern NSString *const INPauseWorkoutIntentIdentifier API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to end workout.
__attribute__((visibility("default"))) extern NSString *const INEndWorkoutIntentIdentifier API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to cancel workout.
__attribute__((visibility("default"))) extern NSString *const INCancelWorkoutIntentIdentifier API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to resume workout.
__attribute__((visibility("default"))) extern NSString *const INResumeWorkoutIntentIdentifier API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to set radio station.
__attribute__((visibility("default"))) extern NSString *const INSetRadioStationIntentIdentifier API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos);
/// The name of a request to send message.
__attribute__((visibility("default"))) extern NSString *const INSendMessageIntentIdentifier API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to search for messages.
__attribute__((visibility("default"))) extern NSString *const INSearchForMessagesIntentIdentifier API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to set message attribute.
__attribute__((visibility("default"))) extern NSString *const INSetMessageAttributeIntentIdentifier API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos);
/// The name of a request to send payment.
__attribute__((visibility("default"))) extern NSString *const INSendPaymentIntentIdentifier API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to request payment.
__attribute__((visibility("default"))) extern NSString *const INRequestPaymentIntentIdentifier API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to search for photos.
__attribute__((visibility("default"))) extern NSString *const INSearchForPhotosIntentIdentifier API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to start photo playback.
__attribute__((visibility("default"))) extern NSString *const INStartPhotoPlaybackIntentIdentifier API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to list ride options.
__attribute__((visibility("default"))) extern NSString *const INListRideOptionsIntentIdentifier API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to request ride.
__attribute__((visibility("default"))) extern NSString *const INRequestRideIntentIdentifier API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The name of a request to get ride status.
__attribute__((visibility("default"))) extern NSString *const INGetRideStatusIntentIdentifier API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos);

#ifdef __cplusplus
}
#endif
