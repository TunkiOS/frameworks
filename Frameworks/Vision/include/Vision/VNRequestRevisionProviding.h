#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0))
@protocol VNRequestRevisionProviding
@property (readonly, assign, nonatomic) NSUInteger requestRevision;
@end

#ifdef __cplusplus
}
#endif
