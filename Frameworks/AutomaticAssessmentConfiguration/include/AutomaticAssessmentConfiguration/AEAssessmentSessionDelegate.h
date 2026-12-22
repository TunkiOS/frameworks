#pragma once
#include <os/availability.h>
#import <AutomaticAssessmentConfiguration/AEVisibility.h>
#import <Foundation/Foundation.h>

@class AEAssessmentConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.4), macCatalyst(14.0), macos(10.15.4)) API_UNAVAILABLE(visionos)
@protocol AEAssessmentSessionDelegate <NSObject>
@optional
- (void)assessmentSessionDidBegin:(nonnull AEAssessmentSession *)session;
- (void)assessmentSession:(nonnull AEAssessmentSession *)session failedToBeginWithError:(nonnull NSError *)error;
- (void)assessmentSession:(nonnull AEAssessmentSession *)session wasInterruptedWithError:(nonnull NSError *)error;
- (void)assessmentSessionDidEnd:(nonnull AEAssessmentSession *)session;
- (void)assessmentSessionDidUpdate:(nonnull AEAssessmentSession *)session API_AVAILABLE(ios(17.5), macCatalyst(15.0), macos(12.0));
- (void)assessmentSession:(nonnull AEAssessmentSession *)session failedToUpdateToConfiguration:(nonnull AEAssessmentConfiguration *)configuration error:(nonnull NSError *)error API_AVAILABLE(ios(17.5), macCatalyst(15.0), macos(12.0));
@end

#ifdef __cplusplus
}
#endif
