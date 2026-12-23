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

/// For the newer commands: compiler task status.
enum MTL4CompilerTaskStatus : NSInteger {
    /// Nothing.
    MTL4CompilerTaskStatusNone = 0,
    /// It is about to run.
    MTL4CompilerTaskStatusScheduled = 1,
    /// Compiling.
    MTL4CompilerTaskStatusCompiling = 2,
    /// Finished.
    MTL4CompilerTaskStatusFinished = 3
};

/// For the newer commands: compiler task.
API_AVAILABLE(ios(26.0), macos(26.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.")
@protocol MTL4CompilerTask <NSObject>
/// The compiler.
@property (readonly) id<MTL4Compiler> _Nonnull compiler;
/// How far it is.
@property (readonly) MTL4CompilerTaskStatus status;
/// Waits until it is done.
- (void)waitUntilCompleted;
@end

#ifdef __cplusplus
}
#endif
