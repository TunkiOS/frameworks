#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <QuickLookThumbnailing/QLThumbnailingBase.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

@class QLThumbnailRepresentation;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) QLThumbnailGenerationRequestRepresentationTypes : NSUInteger;
typedef enum QLThumbnailGenerationRequestRepresentationTypes QLThumbnailGenerationRequestRepresentationTypes;

enum API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) __attribute__((swift_name("QLThumbnailGenerationRequest.RepresentationTypes"))) QLThumbnailGenerationRequestRepresentationTypes : NSUInteger {
    QLThumbnailGenerationRequestRepresentationTypeIcon = 1 << 0,
    QLThumbnailGenerationRequestRepresentationTypeLowQualityThumbnail = 1 << 1,
    QLThumbnailGenerationRequestRepresentationTypeThumbnail = 1 << 2,
    QLThumbnailGenerationRequestRepresentationTypeAll = (9223372036854775807L * 2UL + 1UL)
};

API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default"))) __attribute__((swift_name("QLThumbnailGenerator.Request")))
@interface QLThumbnailGenerationRequest : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithFileAtURL:(nonnull NSURL *)url size:(CGSize)size scale:(CGFloat)scale representationTypes:(QLThumbnailGenerationRequestRepresentationTypes)representationTypes;
@property (copy, nonatomic, null_resettable) UTType *contentType API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (assign, nonatomic) CGFloat minimumDimension;
@property (assign, nonatomic) BOOL iconMode;
@property (readonly, nonatomic) CGSize size;
@property (readonly, nonatomic) CGFloat scale;
@property (readonly, nonatomic) QLThumbnailGenerationRequestRepresentationTypes representationTypes;
@end

#ifdef __cplusplus
}
#endif
