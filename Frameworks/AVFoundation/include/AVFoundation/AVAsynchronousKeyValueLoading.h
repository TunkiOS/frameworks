#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVKeyValueStatus : NSInteger;
typedef enum AVKeyValueStatus AVKeyValueStatus;

enum AVKeyValueStatus : NSInteger {
    AVKeyValueStatusUnknown = 0,
    AVKeyValueStatusLoading = 1,
    AVKeyValueStatusLoaded = 2,
    AVKeyValueStatusFailed = 3,
    AVKeyValueStatusCancelled = 4
};

@protocol AVAsynchronousKeyValueLoading
- (AVKeyValueStatus)statusOfValueForKey:(nonnull NSString *)key error:(NSError * _Nullable * _Nullable)outError;
- (void)loadValuesAsynchronouslyForKeys:(nonnull NSArray<NSString *> *)keys completionHandler:(nullable void (^)(void))handler;
@end

#ifdef __cplusplus
}
#endif
