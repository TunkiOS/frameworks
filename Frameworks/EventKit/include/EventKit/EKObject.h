#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.8))
@interface EKObject : NSObject
@property (readonly, nonatomic) BOOL hasChanges;
#ifdef __cplusplus
// The property's name is a keyword of C++.
- (BOOL)isNew;
#else
@property (readonly, getter=isNew, nonatomic) BOOL new;
#endif
- (void)reset;
- (void)rollback;
- (BOOL)refresh;
@end

#ifdef __cplusplus
}
#endif
