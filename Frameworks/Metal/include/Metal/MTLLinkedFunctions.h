#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>

@protocol MTLFunction;

#ifdef __cplusplus
extern "C" {
#endif

/// Functions that a pipeline can call.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLLinkedFunctions : NSObject <NSCopying>
/// Makes one as usual.
+ (nonnull MTLLinkedFunctions *)linkedFunctions;
/// The functions.
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLFunction>> *functions;
/// The binary functions.
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLFunction>> *binaryFunctions API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
/// The groups.
@property (readwrite, copy, nonatomic, nullable) NSDictionary<NSString *,NSArray<id<MTLFunction>> *> *groups;
/// The private functions.
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLFunction>> *privateFunctions API_AVAILABLE(ios(15.0), macos(12.0));
@end

#ifdef __cplusplus
}
#endif
