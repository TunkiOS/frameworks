#pragma once
#include <os/availability.h>
#import <Metal/MTLTypes.h>

@protocol MTLFunction;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLFunctionLogType : NSUInteger;
typedef enum MTLFunctionLogType MTLFunctionLogType API_AVAILABLE(macos(11.0), ios(14.0));

/// What a shader can have to say.
enum MTLFunctionLogType : NSUInteger {
    /// Validation.
    MTLFunctionLogTypeValidation = 0
};

/// What shaders had to say.
API_AVAILABLE(ios(14.0), macos(11.0))
@protocol MTLLogContainer <NSObject, NSFastEnumeration>
@end

/// A place in a shader's source.
API_AVAILABLE(ios(14.0), macos(11.0))
@protocol MTLFunctionLogDebugLocation <NSObject>
/// The function name.
@property (readonly, nonatomic, nullable) NSString *functionName;
/// The URL.
@property (readonly, nonatomic, nullable) NSURL *URL;
/// The line.
@property (readonly, nonatomic) NSUInteger line;
/// The column.
@property (readonly, nonatomic) NSUInteger column;
@end

/// Something that a shader had to say.
API_AVAILABLE(ios(14.0), macos(11.0))
@protocol MTLFunctionLog <NSObject>
/// The type.
@property (readonly, nonatomic) MTLFunctionLogType type;
/// The encoder label.
@property (readonly, nonatomic, nullable) NSString *encoderLabel;
/// The function.
@property (readonly, nonatomic, nullable) id<MTLFunction> function;
/// The debug location.
@property (readonly, nonatomic, nullable) id<MTLFunctionLogDebugLocation> debugLocation;
@end

#ifdef __cplusplus
}
#endif
