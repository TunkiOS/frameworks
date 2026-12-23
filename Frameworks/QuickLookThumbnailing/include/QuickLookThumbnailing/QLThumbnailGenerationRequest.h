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

/// Which kinds of thumbnails to make.
enum API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) __attribute__((swift_name("QLThumbnailGenerationRequest.RepresentationTypes"))) QLThumbnailGenerationRequestRepresentationTypes : NSUInteger {
    /// The icon of the file's type.
    QLThumbnailGenerationRequestRepresentationTypeIcon = 1 << 0,
    /// One that is quick to get, and may be blurred.
    QLThumbnailGenerationRequestRepresentationTypeLowQualityThumbnail = 1 << 1,
    /// A good one of the size that is asked for.
    QLThumbnailGenerationRequestRepresentationTypeThumbnail = 1 << 2,
    /// All kinds, one after another, each better than the last.
    QLThumbnailGenerationRequestRepresentationTypeAll = (9223372036854775807L * 2UL + 1UL)
};

/// What a thumbnail is to be of, and how large.
API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default"))) __attribute__((swift_name("QLThumbnailGenerator.Request")))
@interface QLThumbnailGenerationRequest : NSObject <NSCopying, NSSecureCoding>
/// Not for programs: a request needs a file.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs: a request needs a file.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Asks for thumbnails of a file, of a size in points and with some pixels to a point.
- (nonnull instancetype)initWithFileAtURL:(nonnull NSURL *)url size:(CGSize)size scale:(CGFloat)scale representationTypes:(QLThumbnailGenerationRequestRepresentationTypes)representationTypes;
/// The type of the file, if it isn't what the name says.
@property (copy, nonatomic, null_resettable) UTType *contentType API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
/// The least width and height in points. There is no thumbnail if it would be smaller.
@property (assign, nonatomic) CGFloat minimumDimension;
/// Whether the thumbnail is to look like an icon.
@property (assign, nonatomic) BOOL iconMode;
/// The largest size in points.
@property (readonly, nonatomic) CGSize size;
/// How many pixels there are to a point.
@property (readonly, nonatomic) CGFloat scale;
/// Which kinds of thumbnails to make.
@property (readonly, nonatomic) QLThumbnailGenerationRequestRepresentationTypes representationTypes;
@end

#ifdef __cplusplus
}
#endif
