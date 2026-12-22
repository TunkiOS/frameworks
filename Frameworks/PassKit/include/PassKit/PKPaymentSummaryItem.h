#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <PassKit/PKConstants.h>

@class PKDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PKPaymentSummaryItemType : NSUInteger;
typedef enum PKPaymentSummaryItemType PKPaymentSummaryItemType;

enum API_AVAILABLE(macos(11.0), ios(9.0), watchos(3.0)) PKPaymentSummaryItemType : NSUInteger {
    PKPaymentSummaryItemTypeFinal,
    PKPaymentSummaryItemTypePending
};

API_AVAILABLE(macos(11.0), ios(8.0), watchos(3.0))
@interface PKPaymentSummaryItem : NSObject
+ (nonnull instancetype)summaryItemWithLabel:(nonnull NSString *)label amount:(nonnull NSDecimalNumber *)amount;
+ (nonnull instancetype)summaryItemWithLabel:(nonnull NSString *)label amount:(nonnull NSDecimalNumber *)amount type:(PKPaymentSummaryItemType)type API_AVAILABLE(macos(11.0), ios(9.0), watchos(3.0));
@property (copy, nonatomic) NSString * _Nonnull label;
@property (copy, nonatomic) NSDecimalNumber * _Nonnull amount;
@property (assign, nonatomic) PKPaymentSummaryItemType type API_AVAILABLE(ios(9.0), macos(11.0), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
