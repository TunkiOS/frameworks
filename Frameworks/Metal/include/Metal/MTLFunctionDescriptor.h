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

/// How to make a function.
enum API_AVAILABLE(macos(11.0), ios(14.0)) MTLFunctionOptions : NSUInteger {
    /// Nothing.
    MTLFunctionOptionNone = 0,
    /// Compile to binary.
    MTLFunctionOptionCompileToBinary API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) = 1 << 0,
    /// Store function in metal pipelines script.
    MTLFunctionOptionStoreFunctionInMetalPipelinesScript API_AVAILABLE(macos(15.0), ios(18.0)) = 1 << 1,
    /// Store function in metal script.
    MTLFunctionOptionStoreFunctionInMetalScript API_DEPRECATED("No longer supported.", macos(14.0, 15.0), ios(17.0, 18.0), tvos(17.0, 18.0)) = 1 << 1,
    /// Fail on binary archive miss.
    MTLFunctionOptionFailOnBinaryArchiveMiss API_AVAILABLE(macos(15.0), ios(18.0)) = 1 << 2,
    /// Pipeline independent.
    MTLFunctionOptionPipelineIndependent API_AVAILABLE(macos(26.0), ios(26.0)) = 1 << 3
};

/// Describes a function to take from a library.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLFunctionDescriptor : NSObject <NSCopying>
/// Makes one as usual.
+ (nonnull MTLFunctionDescriptor *)functionDescriptor;
/// Its name.
@property (copy, nonatomic, nullable) NSString *name;
/// The specialized name.
@property (copy, nonatomic, nullable) NSString *specializedName;
/// The constant values.
@property (copy, nonatomic, nullable) MTLFunctionConstantValues *constantValues;
/// The options.
@property (nonatomic) MTLFunctionOptions options;
/// The binary archives.
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLBinaryArchive>> *binaryArchives API_AVAILABLE(ios(15.0), macos(12.0));
@end

/// Describes a function that says whether a ray hits.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLIntersectionFunctionDescriptor : MTLFunctionDescriptor <NSCopying>
@end

#ifdef __cplusplus
}
#endif
