#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@protocol MLFeatureProvider;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0))
@protocol MLBatchProvider
@property (readonly, nonatomic) NSInteger count;
- (nonnull id<MLFeatureProvider>)featuresAtIndex:(NSInteger)index;
@end

#ifdef __cplusplus
}
#endif
