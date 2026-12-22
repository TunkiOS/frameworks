#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ExecutionPolicy/EPDeveloperTool.h>
#import <ExecutionPolicy/EPErrors.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), macCatalyst(13.0))
@interface EPExecutionPolicy : NSObject
- (nonnull instancetype)init;
- (BOOL)addPolicyExceptionForURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
