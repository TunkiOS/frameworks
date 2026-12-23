#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLResource.h>
#import <Metal/MTLArgument.h>
#import <Metal/MTLFunctionDescriptor.h>

@protocol MTLFunction;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLStitchedLibraryOptions : NSUInteger;
typedef enum MTLStitchedLibraryOptions MTLStitchedLibraryOptions;

/// How to put functions together.
enum API_AVAILABLE(macos(15.0), ios(18.0)) MTLStitchedLibraryOptions : NSUInteger {
    /// Nothing.
    MTLStitchedLibraryOptionNone = 0,
    /// Fail on binary archive miss.
    MTLStitchedLibraryOptionFailOnBinaryArchiveMiss = 1 << 0,
    /// Store library in metal pipelines script.
    MTLStitchedLibraryOptionStoreLibraryInMetalPipelinesScript = 1 << 1
};

/// How functions are put together.
API_AVAILABLE(ios(15.0), macos(12.0))
@protocol MTLFunctionStitchingAttribute <NSObject>
@end

/// Puts each function into the one that calls it.
__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0))
@interface MTLFunctionStitchingAttributeAlwaysInline : NSObject <MTLFunctionStitchingAttribute>
@end

/// A part of a function that is put together.
API_AVAILABLE(ios(15.0), macos(12.0))
@protocol MTLFunctionStitchingNode <NSObject, NSCopying>
@end

/// An argument of a function that is put together.
__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0))
@interface MTLFunctionStitchingInputNode : NSObject <MTLFunctionStitchingNode>
/// The argument index.
@property (readwrite, nonatomic) NSUInteger argumentIndex;
/// Makes one.
- (nonnull instancetype)initWithArgumentIndex:(NSUInteger)argument;
@end

/// A call in a function that is put together.
__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0))
@interface MTLFunctionStitchingFunctionNode : NSObject <MTLFunctionStitchingNode>
/// Its name.
@property (readwrite, copy, nonatomic, nonnull) NSString *name;
/// The arguments.
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLFunctionStitchingNode>> *arguments;
/// The control dependencies.
@property (readwrite, copy, nonatomic, nonnull) NSArray<MTLFunctionStitchingFunctionNode *> *controlDependencies;
/// Makes one.
- (nonnull instancetype)initWithName:(nonnull NSString *)name arguments:(nonnull NSArray<id<MTLFunctionStitchingNode>> *)arguments controlDependencies:(nonnull NSArray<MTLFunctionStitchingFunctionNode *> *)controlDependencies;
@end

/// A function that is put together from others.
__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0))
@interface MTLFunctionStitchingGraph : NSObject <NSCopying>
/// The function name.
@property (readwrite, copy, nonatomic, nonnull) NSString *functionName;
/// The nodes.
@property (readwrite, copy, nonatomic, nonnull) NSArray<MTLFunctionStitchingFunctionNode *> *nodes;
/// The output node.
@property (readwrite, retain, nonatomic, nullable) MTLFunctionStitchingFunctionNode *outputNode;
/// The attributes.
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLFunctionStitchingAttribute>> *attributes;
/// Makes one.
- (nonnull instancetype)initWithFunctionName:(nonnull NSString *)functionName nodes:(nonnull NSArray<MTLFunctionStitchingFunctionNode *> *)nodes outputNode:(nullable MTLFunctionStitchingFunctionNode *)outputNode attributes:(nonnull NSArray<id<MTLFunctionStitchingAttribute>> *)attributes;
@end

/// Describes a library of such functions.
__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0))
@interface MTLStitchedLibraryDescriptor : NSObject <NSCopying>
/// The function graphs.
@property (readwrite, copy, nonatomic, nonnull) NSArray<MTLFunctionStitchingGraph *> *functionGraphs;
/// The functions.
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLFunction>> *functions;
/// The binary archives.
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLBinaryArchive>> *binaryArchives API_AVAILABLE(ios(18.0), macos(15.0));
/// The options.
@property (readwrite, nonatomic) MTLStitchedLibraryOptions options API_AVAILABLE(ios(18.0), macos(15.0));
@end

#ifdef __cplusplus
}
#endif
