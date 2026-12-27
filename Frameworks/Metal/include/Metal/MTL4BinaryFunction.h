#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLLibrary.h>

#ifdef __cplusplus
extern "C" {
#endif

/// For the newer commands: binary function.
API_AVAILABLE(ios(26.0), macos(26.0))
NS_SWIFT_SENDABLE
@protocol MTL4BinaryFunction <NSObject>
/// Its name.
@property (readonly, nullable) NSString *name;
/// The function type.
@property (readonly) MTLFunctionType functionType;
@end

#ifdef __cplusplus
}
#endif
