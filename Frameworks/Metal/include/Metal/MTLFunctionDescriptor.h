#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLArgument.h>
#import <Metal/MTLFunctionConstantValues.h>

@protocol MTLBinaryArchive;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLFunctionOptions : NSUInteger;
typedef enum MTLFunctionOptions MTLFunctionOptions;

enum API_AVAILABLE(macos(11.0), ios(14.0)) MTLFunctionOptions : NSUInteger {
    MTLFunctionOptionNone = 0,
    MTLFunctionOptionCompileToBinary API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) = 1 << 0,
    MTLFunctionOptionStoreFunctionInMetalPipelinesScript API_AVAILABLE(macos(15.0), ios(18.0)) = 1 << 1,
    MTLFunctionOptionStoreFunctionInMetalScript API_DEPRECATED("No longer supported.", macos(14.0, 15.0), ios(17.0, 18.0), tvos(17.0, 18.0)) = 1 << 1,
    MTLFunctionOptionFailOnBinaryArchiveMiss API_AVAILABLE(macos(15.0), ios(18.0)) = 1 << 2,
    MTLFunctionOptionPipelineIndependent API_AVAILABLE(macos(26.0), ios(26.0)) = 1 << 3
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLFunctionDescriptor : NSObject <NSCopying>
+ (nonnull MTLFunctionDescriptor *)functionDescriptor;
@property (copy, nonatomic, nullable) NSString *name;
@property (copy, nonatomic, nullable) NSString *specializedName;
@property (copy, nonatomic, nullable) MTLFunctionConstantValues *constantValues;
@property (nonatomic) MTLFunctionOptions options;
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLBinaryArchive>> *binaryArchives API_AVAILABLE(ios(15.0), macos(12.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLIntersectionFunctionDescriptor : MTLFunctionDescriptor <NSCopying>
@end

#ifdef __cplusplus
}
#endif
