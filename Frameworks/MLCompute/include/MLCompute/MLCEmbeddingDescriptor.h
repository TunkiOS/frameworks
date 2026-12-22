#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCEmbeddingDescriptor : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) NSNumber *embeddingCount __attribute__((swift_private));
@property (readonly, nonatomic) NSNumber *embeddingDimension __attribute__((swift_private));
@property (readonly, nonatomic) NSNumber *paddingIndex __attribute__((swift_private));
@property (readonly, nonatomic) NSNumber *maximumNorm __attribute__((swift_private));
@property (readonly, nonatomic) NSNumber *pNorm __attribute__((swift_private));
@property (readonly, nonatomic) BOOL scalesGradientByFrequency;
+ (instancetype _Nullable)descriptorWithEmbeddingCount:(nonnull NSNumber *)embeddingCount embeddingDimension:(nonnull NSNumber *)embeddingDimension __attribute__((swift_private));
+ (instancetype _Nullable)descriptorWithEmbeddingCount:(nonnull NSNumber *)embeddingCount embeddingDimension:(nonnull NSNumber *)embeddingDimension paddingIndex:(NSNumber * _Nullable)paddingIndex maximumNorm:(NSNumber * _Nullable)maximumNorm pNorm:(NSNumber * _Nullable)pNorm scalesGradientByFrequency:(BOOL)scalesGradientByFrequency __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
