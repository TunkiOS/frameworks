#pragma once
#include <os/availability.h>
#import <PassKit/PKPaymentSummaryItem.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0))
@interface PKDeferredPaymentSummaryItem : PKPaymentSummaryItem
@property (copy, nonatomic) NSDate * _Nonnull deferredDate;
@end

#ifdef __cplusplus
}
#endif
