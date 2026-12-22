#pragma once
#include <os/availability.h>
#import <Metal/MTLTypes.h>

@protocol MTLFunction;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLFunctionLogType : NSUInteger;
typedef enum MTLFunctionLogType MTLFunctionLogType API_AVAILABLE(macos(11.0), ios(14.0));

enum MTLFunctionLogType : NSUInteger {
    MTLFunctionLogTypeValidation = 0
};

API_AVAILABLE(ios(14.0), macos(11.0))
@protocol MTLLogContainer <NSObject, NSFastEnumeration>
@end

API_AVAILABLE(ios(14.0), macos(11.0))
@protocol MTLFunctionLogDebugLocation <NSObject>
@property (readonly, nonatomic, nullable) NSString *functionName;
@property (readonly, nonatomic, nullable) NSURL *URL;
@property (readonly, nonatomic) NSUInteger line;
@property (readonly, nonatomic) NSUInteger column;
@end

API_AVAILABLE(ios(14.0), macos(11.0))
@protocol MTLFunctionLog <NSObject>
@property (readonly, nonatomic) MTLFunctionLogType type;
@property (readonly, nonatomic, nullable) NSString *encoderLabel;
@property (readonly, nonatomic, nullable) id<MTLFunction> function;
@property (readonly, nonatomic, nullable) id<MTLFunctionLogDebugLocation> debugLocation;
@end

#ifdef __cplusplus
}
#endif
