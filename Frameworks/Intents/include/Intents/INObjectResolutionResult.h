#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INObject;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the object in a request.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INObjectResolutionResult : INIntentResolutionResult
/// It is this object.
+ (nonnull instancetype)successWithResolvedObject:(nonnull INObject *)resolvedObject __attribute__((swift_name("success(with:)")));
/// It can be any of these objects. The user is asked which.
+ (nonnull instancetype)disambiguationWithObjectsToDisambiguate:(nonnull NSArray<INObject *> *)objectsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this object. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithObjectToConfirm:(nullable INObject *)objectToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
