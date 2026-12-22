#pragma once
#include <os/availability.h>
#import <AutomaticAssessmentConfiguration/AEVisibility.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSErrorDomain AEAssessmentErrorDomain API_AVAILABLE(ios(13.4), macos(10.15.4), macCatalyst(14.0)) API_UNAVAILABLE(visionos);
enum AEAssessmentErrorCode : NSInteger;
typedef enum AEAssessmentErrorCode AEAssessmentErrorCode API_AVAILABLE(ios(13.4), macos(10.15.4), macCatalyst(14.0)) API_UNAVAILABLE(visionos);

enum __attribute__((ns_error_domain(AEAssessmentErrorDomain))) AEAssessmentErrorCode : NSInteger {
    AEAssessmentErrorUnknown = 1,
    AEAssessmentErrorUnsupportedPlatform API_AVAILABLE(ios(16.0), macos(13.0), macCatalyst(16.0)) = 2,
    AEAssessmentErrorMultipleParticipantsNotSupported API_AVAILABLE(ios(17.5), macos(14.5), macCatalyst(17.5)) = 3,
    AEAssessmentErrorConfigurationUpdatesNotSupported API_AVAILABLE(ios(17.5), macos(14.5), macCatalyst(17.5)) = 4,
    AEAssessmentErrorRequiredParticipantsNotAvailable API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0)) = 5
};
__attribute__((visibility("default"))) extern NSString *AENotInstalledParticipantsKey __attribute__((swift_private)) API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0)) API_UNAVAILABLE(visionos);
__attribute__((visibility("default"))) extern NSString *AERestrictedSystemParticipantsKey __attribute__((swift_private)) API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0)) API_UNAVAILABLE(visionos);

#ifdef __cplusplus
}
#endif
