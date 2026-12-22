#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCMultiheadAttentionDescriptor : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) NSUInteger modelDimension;
@property (readonly, nonatomic) NSUInteger keyDimension;
@property (readonly, nonatomic) NSUInteger valueDimension;
@property (readonly, nonatomic) NSUInteger headCount;
@property (readonly, nonatomic) float dropout;
@property (readonly, nonatomic) BOOL hasBiases;
@property (readonly, nonatomic) BOOL hasAttentionBiases;
@property (readonly, nonatomic) BOOL addsZeroAttention;
+ (instancetype _Nullable)descriptorWithModelDimension:(NSUInteger)modelDimension keyDimension:(NSUInteger)keyDimension valueDimension:(NSUInteger)valueDimension headCount:(NSUInteger)headCount dropout:(float)dropout hasBiases:(BOOL)hasBiases hasAttentionBiases:(BOOL)hasAttentionBiases addsZeroAttention:(BOOL)addsZeroAttention;
+ (nonnull instancetype)descriptorWithModelDimension:(NSUInteger)modelDimension headCount:(NSUInteger)headCount;
@end

#ifdef __cplusplus
}
#endif
