#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@interface NSObject(SyncUIHelperInformalProtocol)
- (NSAttributedString *)attributedStringForPropertiesWithNames:(NSArray *)propertyNames inRecord:(NSDictionary *)record comparisonRecords:(NSArray *)comparisonRecords defaultAttributes:(NSDictionary *)defaultAttributes API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSAttributedString *)attributedStringForIdentityPropertiesWithNames:(NSArray *)propertyNames inRecord:(NSDictionary *)record comparisonRecords:(NSArray *)comparisonRecords firstLineAttributes:(NSDictionary *)firstLineAttributes secondLineAttributes:(NSDictionary *)secondLineAttributes API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
@end
