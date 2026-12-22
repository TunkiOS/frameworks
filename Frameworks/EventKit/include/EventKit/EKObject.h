#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.8))
@interface EKObject : NSObject
@property (readonly, nonatomic) BOOL hasChanges;
@property (readonly, getter=isNew, nonatomic) BOOL new;
- (void)reset;
- (void)rollback;
- (BOOL)refresh;
@end

#ifdef __cplusplus
}
#endif
