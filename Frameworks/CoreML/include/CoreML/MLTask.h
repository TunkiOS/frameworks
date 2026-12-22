#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLExport.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MLTaskState : NSInteger;
typedef enum MLTaskState MLTaskState API_AVAILABLE(macos(10.15), ios(13.0), tvos(14.0));

enum MLTaskState : NSInteger {
    MLTaskStateSuspended = 1,
    MLTaskStateRunning = 2,
    MLTaskStateCancelling = 3,
    MLTaskStateCompleted = 4,
    MLTaskStateFailed = 5
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0), tvos(14.0))
@interface MLTask : NSObject
@property (readonly, copy, nonatomic) NSString * _Nonnull taskIdentifier;
@property (readonly, assign, atomic) MLTaskState state;
@property (readonly, copy, atomic, nullable) NSError *error;
- (void)resume;
- (void)cancel;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull id)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
