#pragma once
#include <os/availability.h>
#import <PHASE/PHASETypes.h>

typedef NSString *PHASESpatialCategory __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const PHASESpatialCategory _Nonnull PHASESpatialCategoryDirectPathTransmission;
__attribute__((visibility("default"))) extern const PHASESpatialCategory _Nonnull PHASESpatialCategoryEarlyReflections;
__attribute__((visibility("default"))) extern const PHASESpatialCategory _Nonnull PHASESpatialCategoryLateReverb;
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) PHASESpatialPipelineFlags : NSUInteger;
typedef enum PHASESpatialPipelineFlags PHASESpatialPipelineFlags;

enum __attribute__((swift_name("PHASESpatialPipeline.Flags"))) PHASESpatialPipelineFlags : NSUInteger {
    PHASESpatialPipelineFlagDirectPathTransmission = 1UL << 0,
    PHASESpatialPipelineFlagEarlyReflections = 1UL << 1,
    PHASESpatialPipelineFlagLateReverb = 1UL << 2
};
@class PHASENumberMetaParameterDefinition;

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASESpatialPipelineEntry : NSObject
@property (nonatomic) double sendLevel;
@property (nonatomic, strong, nullable) PHASENumberMetaParameterDefinition *sendLevelMetaParameterDefinition;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASESpatialPipeline : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nullable instancetype)initWithFlags:(PHASESpatialPipelineFlags)flags __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) PHASESpatialPipelineFlags flags;
@property (readonly, copy) NSDictionary<PHASESpatialCategory,PHASESpatialPipelineEntry *> * _Nonnull entries;
@end

#ifdef __cplusplus
}
#endif
