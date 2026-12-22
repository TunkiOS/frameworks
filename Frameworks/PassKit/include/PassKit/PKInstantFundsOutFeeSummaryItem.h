#pragma once
#include <os/availability.h>
#import <PassKit/PKPaymentSummaryItem.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos)
@interface PKInstantFundsOutFeeSummaryItem : PKPaymentSummaryItem
@end

#ifdef __cplusplus
}
#endif
