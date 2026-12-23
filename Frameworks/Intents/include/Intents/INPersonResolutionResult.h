#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INPerson;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the person in a request.
API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INPersonResolutionResult : INIntentResolutionResult
/// It is this person.
+ (nonnull instancetype)successWithResolvedPerson:(nonnull INPerson *)resolvedPerson __attribute__((swift_name("success(with:)")));
/// It can be any of these people. The user is asked which.
+ (nonnull instancetype)disambiguationWithPeopleToDisambiguate:(nonnull NSArray<INPerson *> *)peopleToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this person. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithPersonToConfirm:(nullable INPerson *)personToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
