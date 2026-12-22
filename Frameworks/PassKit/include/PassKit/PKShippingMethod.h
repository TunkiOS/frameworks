#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <PassKit/PKPaymentSummaryItem.h>
#import <PassKit/PKDateComponentsRange.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(8.0), watchos(3.0))
@interface PKShippingMethod : PKPaymentSummaryItem
@property (copy, nonatomic, nullable) NSString *identifier;
@property (copy, nonatomic, nullable) NSString *detail;
@property (copy, nonatomic, nullable) PKDateComponentsRange *dateComponentsRange API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0));
@end

#ifdef __cplusplus
}
#endif
