#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@interface PKPassRelevantDate : NSObject
@property (readonly, copy, nonatomic, nullable) NSDateInterval *interval;
@property (readonly, copy, nonatomic, nullable) NSDate *date;
@end

@interface PKPassRelevantDate()
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end
