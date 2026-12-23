#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVKeyValueStatus : NSInteger;
typedef enum AVKeyValueStatus AVKeyValueStatus;

/// Whether a property is loaded.
enum AVKeyValueStatus : NSInteger {
    /// Nobody asked for it.
    AVKeyValueStatusUnknown = 0,
    /// It is being loaded.
    AVKeyValueStatusLoading = 1,
    /// It is there.
    AVKeyValueStatusLoaded = 2,
    /// It couldn't be loaded.
    AVKeyValueStatusFailed = 3,
    /// Loading was stopped.
    AVKeyValueStatusCancelled = 4
};

/// Loads properties without making anyone wait.
@protocol AVAsynchronousKeyValueLoading
/// Whether a property is loaded, and why not if that failed.
- (AVKeyValueStatus)statusOfValueForKey:(nonnull NSString *)key error:(NSError * _Nullable * _Nullable)outError;
/// Loads some properties, and calls back once for all.
- (void)loadValuesAsynchronouslyForKeys:(nonnull NSArray<NSString *> *)keys completionHandler:(nullable void (^)(void))handler;
@end

#ifdef __cplusplus
}
#endif
