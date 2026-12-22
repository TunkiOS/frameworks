#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <NearbyInteraction/NIExport.h>

typedef NSString *NIAlgorithmConvergenceStatusReason __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NIAlgorithmConvergenceStatus.Reason"))) API_AVAILABLE(ios(16.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0)) extern const NIAlgorithmConvergenceStatusReason _Nonnull NIAlgorithmConvergenceStatusReasonInsufficientHorizontalSweep API_UNAVAILABLE(macos, tvos);
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0)) extern const NIAlgorithmConvergenceStatusReason _Nonnull NIAlgorithmConvergenceStatusReasonInsufficientVerticalSweep API_UNAVAILABLE(macos, tvos);
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0)) extern const NIAlgorithmConvergenceStatusReason _Nonnull NIAlgorithmConvergenceStatusReasonInsufficientMovement API_UNAVAILABLE(macos, tvos);
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0)) extern const NIAlgorithmConvergenceStatusReason _Nonnull NIAlgorithmConvergenceStatusReasonInsufficientLighting API_UNAVAILABLE(macos, tvos);
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0)) extern NSString * _Nonnull NIAlgorithmConvergenceStatusReasonDescription(const NIAlgorithmConvergenceStatusReason _Nonnull reason) API_UNAVAILABLE(macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");

#ifdef __cplusplus
}
#endif
