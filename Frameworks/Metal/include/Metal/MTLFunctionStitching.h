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

enum API_AVAILABLE(macos(15.0), ios(18.0)) MTLStitchedLibraryOptions : NSUInteger {
    MTLStitchedLibraryOptionNone = 0,
    MTLStitchedLibraryOptionFailOnBinaryArchiveMiss = 1 << 0,
    MTLStitchedLibraryOptionStoreLibraryInMetalPipelinesScript = 1 << 1
};

API_AVAILABLE(ios(15.0), macos(12.0))
@protocol MTLFunctionStitchingAttribute <NSObject>
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0))
@interface MTLFunctionStitchingAttributeAlwaysInline : NSObject <MTLFunctionStitchingAttribute>
@end

API_AVAILABLE(ios(15.0), macos(12.0))
@protocol MTLFunctionStitchingNode <NSObject, NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0))
@interface MTLFunctionStitchingInputNode : NSObject <MTLFunctionStitchingNode>
@property (readwrite, nonatomic) NSUInteger argumentIndex;
- (nonnull instancetype)initWithArgumentIndex:(NSUInteger)argument;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0))
@interface MTLFunctionStitchingFunctionNode : NSObject <MTLFunctionStitchingNode>
@property (readwrite, copy, nonatomic, nonnull) NSString *name;
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLFunctionStitchingNode>> *arguments;
@property (readwrite, copy, nonatomic, nonnull) NSArray<MTLFunctionStitchingFunctionNode *> *controlDependencies;
- (nonnull instancetype)initWithName:(nonnull NSString *)name arguments:(nonnull NSArray<id<MTLFunctionStitchingNode>> *)arguments controlDependencies:(nonnull NSArray<MTLFunctionStitchingFunctionNode *> *)controlDependencies;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0))
@interface MTLFunctionStitchingGraph : NSObject <NSCopying>
@property (readwrite, copy, nonatomic, nonnull) NSString *functionName;
@property (readwrite, copy, nonatomic, nonnull) NSArray<MTLFunctionStitchingFunctionNode *> *nodes;
@property (readwrite, retain, nonatomic, nullable) MTLFunctionStitchingFunctionNode *outputNode;
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLFunctionStitchingAttribute>> *attributes;
- (nonnull instancetype)initWithFunctionName:(nonnull NSString *)functionName nodes:(nonnull NSArray<MTLFunctionStitchingFunctionNode *> *)nodes outputNode:(nullable MTLFunctionStitchingFunctionNode *)outputNode attributes:(nonnull NSArray<id<MTLFunctionStitchingAttribute>> *)attributes;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0))
@interface MTLStitchedLibraryDescriptor : NSObject <NSCopying>
@property (readwrite, copy, nonatomic, nonnull) NSArray<MTLFunctionStitchingGraph *> *functionGraphs;
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLFunction>> *functions;
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLBinaryArchive>> *binaryArchives API_AVAILABLE(ios(18.0), macos(15.0));
@property (readwrite, nonatomic) MTLStitchedLibraryOptions options API_AVAILABLE(ios(18.0), macos(15.0));
@end

#ifdef __cplusplus
}
#endif
