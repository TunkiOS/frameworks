#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLLibrary.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4BinaryFunction <NSObject>
@property (readonly, nullable) NSString *name;
@property (readonly) MTLFunctionType functionType;
@end

#ifdef __cplusplus
}
#endif
