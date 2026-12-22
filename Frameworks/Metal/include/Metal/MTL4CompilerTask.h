#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>

@protocol MTL4Compiler;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTL4CompilerTaskStatus : NSInteger;
typedef enum MTL4CompilerTaskStatus MTL4CompilerTaskStatus API_AVAILABLE(macos(26.0), ios(26.0));

enum MTL4CompilerTaskStatus : NSInteger {
    MTL4CompilerTaskStatusNone = 0,
    MTL4CompilerTaskStatusScheduled = 1,
    MTL4CompilerTaskStatusCompiling = 2,
    MTL4CompilerTaskStatusFinished = 3
};

API_AVAILABLE(ios(26.0), macos(26.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.")
@protocol MTL4CompilerTask <NSObject>
@property (readonly) id<MTL4Compiler> _Nonnull compiler;
@property (readonly) MTL4CompilerTaskStatus status;
- (void)waitUntilCompleted;
@end

#ifdef __cplusplus
}
#endif
