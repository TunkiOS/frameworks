#pragma once
#include <os/availability.h>
#import <PassKit/PKPaymentSummaryItem.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0))
@interface PKRecurringPaymentSummaryItem : PKPaymentSummaryItem
@property (copy, nonatomic, nullable) NSDate *startDate;
@property (assign, nonatomic) NSCalendarUnit intervalUnit;
@property (assign, nonatomic) NSInteger intervalCount;
@property (copy, nonatomic, nullable) NSDate *endDate;
@end

#ifdef __cplusplus
}
#endif
