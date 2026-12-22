#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_private)) API_AVAILABLE(ios(14.0), macos(11.0))
@interface PKFloatRange : NSObject <NSCopying>
@property (readonly, nonatomic) CGFloat lowerBound;
@property (readonly, nonatomic) CGFloat upperBound;
- (nonnull instancetype)initWithLowerBound:(CGFloat)lowerBound upperBound:(CGFloat)upperBound;
@end

#ifdef __cplusplus
}
#endif
