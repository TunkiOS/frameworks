#pragma once
#include <os/availability.h>
#import <Intents/INIntents.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(11.0, 13.0)) API_UNAVAILABLE(macos, tvos)
@protocol INCallsDomainHandling <INStartAudioCallIntentHandling, INStartVideoCallIntentHandling, INSearchCallHistoryIntentHandling>
@end

API_DEPRECATED("No longer supported.", ios(10.3, 13.0), watchos(3.2, 6.0)) API_UNAVAILABLE(macos, tvos)
@protocol INCarCommandsDomainHandling <INActivateCarSignalIntentHandling, INSetCarLockStatusIntentHandling, INGetCarLockStatusIntentHandling, INGetCarPowerLevelStatusIntentHandling>
@end

API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos, watchos)
@protocol INCarPlayDomainHandling <INSetAudioSourceInCarIntentHandling, INSetClimateSettingsInCarIntentHandling, INSetDefrosterSettingsInCarIntentHandling, INSetSeatSettingsInCarIntentHandling, INSetProfileInCarIntentHandling, INSaveProfileInCarIntentHandling>
@end

API_DEPRECATED("No longer supported.", ios(10.0, 13.0), watchos(3.2, 6.0)) API_UNAVAILABLE(macos, tvos)
@protocol INWorkoutsDomainHandling <INStartWorkoutIntentHandling, INPauseWorkoutIntentHandling, INEndWorkoutIntentHandling, INCancelWorkoutIntentHandling, INResumeWorkoutIntentHandling>
@end

API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INRadioDomainHandling <INSetRadioStationIntentHandling>
@end

API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos)
@protocol INMessagesDomainHandling <INSendMessageIntentHandling, INSearchForMessagesIntentHandling, INSetMessageAttributeIntentHandling>
@end

API_DEPRECATED("No longer supported.", ios(11.0, 13.0), watchos(4.0, 6.0)) API_UNAVAILABLE(macos, tvos)
@protocol INPaymentsDomainHandling <INSendPaymentIntentHandling, INRequestPaymentIntentHandling, INPayBillIntentHandling, INSearchForBillsIntentHandling, INSearchForAccountsIntentHandling, INTransferMoneyIntentHandling>
@end

API_DEPRECATED("No longer supported.", ios(10.0, 13.0), watchos(3.2, 6.0)) API_UNAVAILABLE(macos, tvos)
@protocol INPhotosDomainHandling <INSearchForPhotosIntentHandling, INStartPhotoPlaybackIntentHandling>
@end

API_DEPRECATED("No longer supported.", ios(11.0, 13.0), watchos(4.0, 6.0)) API_UNAVAILABLE(macos, tvos)
@protocol INRidesharingDomainHandling <INListRideOptionsIntentHandling, INRequestRideIntentHandling, INGetRideStatusIntentHandling, INCancelRideIntentHandling, INSendRideFeedbackIntentHandling>
@end

API_DEPRECATED("No longer supported.", ios(11.0, 13.0), watchos(4.0, 6.0)) API_UNAVAILABLE(macos, tvos)
@protocol INNotebookDomainHandling <INCreateNoteIntentHandling, INAppendToNoteIntentHandling, INAddTasksIntentHandling, INCreateTaskListIntentHandling, INSetTaskAttributeIntentHandling, INSearchForNotebookItemsIntentHandling>
@end

API_DEPRECATED("No longer supported.", ios(11.0, 13.0), watchos(4.0, 6.0)) API_UNAVAILABLE(macos, tvos)
@protocol INVisualCodeDomainHandling <INGetVisualCodeIntentHandling>
@end

#ifdef __cplusplus
}
#endif
