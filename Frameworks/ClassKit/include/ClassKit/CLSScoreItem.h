#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ClassKit/CLSActivityItem.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos)
@interface CLSScoreItem : CLSActivityItem
@property (assign, nonatomic) double score;
@property (assign, nonatomic) double maxScore;
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title score:(double)score maxScore:(double)maxScore __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
