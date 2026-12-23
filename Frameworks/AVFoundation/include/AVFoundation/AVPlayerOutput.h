#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <CoreMedia/CMTaggedBufferGroup.h>
#import <CoreMedia/CMTagCollection.h>
#import <CoreGraphics/CGAffineTransform.h>

@class AVVideoOutputSpecification;
@class AVPlayerVideoOutputConfiguration;
@class AVPlayerItem;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.2), ios(17.2), tvos(17.2), watchos(10.2), visionos(1.1))
@interface AVPlayerVideoOutput : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithSpecification:(nonnull AVVideoOutputSpecification *)specification;
- (CMTaggedBufferGroupRef _Nullable)copyTaggedBufferGroupForHostTime:(CMTime)hostTime presentationTimeStamp:(CMTime * _Nullable)presentationTimeStampOut activeConfiguration:(AVPlayerVideoOutputConfiguration * _Nullable * _Nullable)activeConfigurationOut __attribute__((swift_private)) __attribute__((cf_returns_retained));
@end

enum __attribute__((enum_extensibility(open))) CMTagCollectionVideoOutputPreset : uint32_t;
typedef enum CMTagCollectionVideoOutputPreset CMTagCollectionVideoOutputPreset;

enum API_AVAILABLE(macos(14.2), ios(17.2), tvos(17.2), watchos(10.2), visionos(1.1)) __attribute__((swift_private)) CMTagCollectionVideoOutputPreset : uint32_t {
    kCMTagCollectionVideoOutputPreset_Monoscopic,
    kCMTagCollectionVideoOutputPreset_Stereoscopic
};
extern OSStatus CMTagCollectionCreateWithVideoOutputPreset(CFAllocatorRef _Nullable allocator, CMTagCollectionVideoOutputPreset preset, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull newCollectionOut) API_AVAILABLE(macos(14.2), ios(17.2), tvos(17.2), watchos(10.2), visionos(1.1)) __attribute__((swift_private));

API_AVAILABLE(macos(14.2), ios(17.2), tvos(17.2), watchos(10.2), visionos(1.1))
@interface AVVideoOutputSpecification : NSObject <NSCopying>
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithTagCollections:(nonnull NSArray *)tagCollections __attribute__((objc_designated_initializer)) __attribute__((swift_private));
- (void)setOutputPixelBufferAttributes:(nullable NSDictionary<NSString *,id> *)pixelBufferAttributes forTagCollection:(nonnull CMTagCollectionRef)tagCollection __attribute__((swift_private)) API_DEPRECATED("No longer supported.", macos(14.2, 27.0), ios(17.2, 27.0), tvos(17.2, 27.0), watchos(10.2, 27.0), visionos(1.1, 27.0));
- (void)setOutputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings forTagCollection:(nonnull CMTagCollectionRef)tagCollection __attribute__((swift_private)) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
@property (readonly, copy, nonatomic, nonnull) NSArray *preferredTagCollections __attribute__((swift_private));
@property (readwrite, copy, nonatomic, nullable) NSDictionary<NSString *,id> *defaultPixelBufferAttributes API_DEPRECATED("No longer supported.", ios(17.2, 27.0), macos(14.2, 27.0), tvos(17.2, 27.0), watchos(10.2, 27.0), visionos(1.1, 27.0));
@property (readwrite, copy, nonatomic, nullable) NSDictionary<NSString *,id> *defaultOutputSettings API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@end

API_AVAILABLE(macos(14.2), ios(17.2), tvos(17.2), watchos(10.2), visionos(1.1))
@interface AVPlayerVideoOutputConfiguration : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, weak) AVPlayerItem * _Nullable sourcePlayerItem;
@property (readonly, copy, nonatomic, nonnull) NSArray *dataChannelDescriptions __attribute__((swift_private));
/// How its pictures have to be turned to be upright.
@property (readonly, nonatomic) CGAffineTransform preferredTransform API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@property (readonly, nonatomic) CMTime activationTime;
@end

#ifdef __cplusplus
}
#endif
