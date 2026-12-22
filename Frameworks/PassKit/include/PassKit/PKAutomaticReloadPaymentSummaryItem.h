#pragma once
#include <os/availability.h>
#import <PassKit/PKPaymentSummaryItem.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos)
@interface PKAutomaticReloadPaymentSummaryItem : PKPaymentSummaryItem
@property (nonatomic, strong) NSDecimalNumber * _Nonnull thresholdAmount;
@end

#ifdef __cplusplus
}
#endif
