#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

typedef NSString *SCSensitiveContentType __attribute__((swift_wrapper(enum))) __attribute__((swift_name("SCSensitivityAnalysis.ContentType"))) API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(watchos, tvos);

#ifdef __cplusplus
extern "C" {
#endif

extern const SCSensitiveContentType _Nonnull SCSensitiveContentTypeSexuallyExplicit API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(watchos, tvos);
extern const SCSensitiveContentType _Nonnull SCSensitiveContentTypeGoreOrViolence API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(watchos, tvos);

API_AVAILABLE(macos(14.0), ios(17.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos)
@interface SCSensitivityAnalysis : NSObject
@property (readonly, getter=isSensitive) BOOL sensitive;
@property (readonly, copy, nonatomic, nonnull) NSSet<SCSensitiveContentType> *detectedTypes API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
