#pragma once
#include <os/availability.h>
#import <Intents/INIntents.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Something that can do everything about calls.
API_DEPRECATED("No longer supported.", ios(11.0, 13.0)) API_UNAVAILABLE(macos, tvos)
@protocol INCallsDomainHandling <INStartAudioCallIntentHandling, INStartVideoCallIntentHandling, INSearchCallHistoryIntentHandling>
@end

/// Something that can do everything about car commands.
API_DEPRECATED("No longer supported.", ios(10.3, 13.0), watchos(3.2, 6.0)) API_UNAVAILABLE(macos, tvos)
@protocol INCarCommandsDomainHandling <INActivateCarSignalIntentHandling, INSetCarLockStatusIntentHandling, INGetCarLockStatusIntentHandling, INGetCarPowerLevelStatusIntentHandling>
@end

/// Something that can do everything about car play.
API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos, watchos)
@protocol INCarPlayDomainHandling <INSetAudioSourceInCarIntentHandling, INSetClimateSettingsInCarIntentHandling, INSetDefrosterSettingsInCarIntentHandling, INSetSeatSettingsInCarIntentHandling, INSetProfileInCarIntentHandling, INSaveProfileInCarIntentHandling>
@end

/// Something that can do everything about workouts.
API_DEPRECATED("No longer supported.", ios(10.0, 13.0), watchos(3.2, 6.0)) API_UNAVAILABLE(macos, tvos)
@protocol INWorkoutsDomainHandling <INStartWorkoutIntentHandling, INPauseWorkoutIntentHandling, INEndWorkoutIntentHandling, INCancelWorkoutIntentHandling, INResumeWorkoutIntentHandling>
@end

/// Something that can do everything about radio.
API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INRadioDomainHandling <INSetRadioStationIntentHandling>
@end

/// Something that can do everything about messages.
API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos)
@protocol INMessagesDomainHandling <INSendMessageIntentHandling, INSearchForMessagesIntentHandling, INSetMessageAttributeIntentHandling>
@end

/// Something that can do everything about payments.
API_DEPRECATED("No longer supported.", ios(11.0, 13.0), watchos(4.0, 6.0)) API_UNAVAILABLE(macos, tvos)
@protocol INPaymentsDomainHandling <INSendPaymentIntentHandling, INRequestPaymentIntentHandling, INPayBillIntentHandling, INSearchForBillsIntentHandling, INSearchForAccountsIntentHandling, INTransferMoneyIntentHandling>
@end

/// Something that can do everything about photos.
API_DEPRECATED("No longer supported.", ios(10.0, 13.0), watchos(3.2, 6.0)) API_UNAVAILABLE(macos, tvos)
@protocol INPhotosDomainHandling <INSearchForPhotosIntentHandling, INStartPhotoPlaybackIntentHandling>
@end

/// Something that can do everything about ridesharing.
API_DEPRECATED("No longer supported.", ios(11.0, 13.0), watchos(4.0, 6.0)) API_UNAVAILABLE(macos, tvos)
@protocol INRidesharingDomainHandling <INListRideOptionsIntentHandling, INRequestRideIntentHandling, INGetRideStatusIntentHandling, INCancelRideIntentHandling, INSendRideFeedbackIntentHandling>
@end

/// Something that can do everything about notebook.
API_DEPRECATED("No longer supported.", ios(11.0, 13.0), watchos(4.0, 6.0)) API_UNAVAILABLE(macos, tvos)
@protocol INNotebookDomainHandling <INCreateNoteIntentHandling, INAppendToNoteIntentHandling, INAddTasksIntentHandling, INCreateTaskListIntentHandling, INSetTaskAttributeIntentHandling, INSearchForNotebookItemsIntentHandling>
@end

/// Something that can do everything about visual code.
API_DEPRECATED("No longer supported.", ios(11.0, 13.0), watchos(4.0, 6.0)) API_UNAVAILABLE(macos, tvos)
@protocol INVisualCodeDomainHandling <INGetVisualCodeIntentHandling>
@end

#ifdef __cplusplus
}
#endif
