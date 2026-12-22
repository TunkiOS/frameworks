#pragma once
#include <os/availability.h>
#import <CoreML/CoreML.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0))
@protocol MLWritable <NSObject>
- (BOOL)writeToURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
