#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>

@protocol MTLFunction;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLLinkedFunctions : NSObject <NSCopying>
+ (nonnull MTLLinkedFunctions *)linkedFunctions;
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLFunction>> *functions;
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLFunction>> *binaryFunctions API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
@property (readwrite, copy, nonatomic, nullable) NSDictionary<NSString *,NSArray<id<MTLFunction>> *> *groups;
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLFunction>> *privateFunctions API_AVAILABLE(ios(15.0), macos(12.0));
@end

#ifdef __cplusplus
}
#endif
