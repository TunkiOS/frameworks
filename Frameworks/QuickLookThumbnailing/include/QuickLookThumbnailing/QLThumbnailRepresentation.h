#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <QuickLookThumbnailing/QLThumbnailingBase.h>

@class UIImage;
@class NSImage;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) QLThumbnailRepresentationType : NSInteger;
typedef enum QLThumbnailRepresentationType QLThumbnailRepresentationType;

/// What kind of thumbnail this is.
enum API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) __attribute__((swift_name("QLThumbnailRepresentation.RepresentationType"))) QLThumbnailRepresentationType : NSInteger {
    /// The icon of the file's type.
    QLThumbnailRepresentationTypeIcon = 0,
    /// One that was quick to get.
    QLThumbnailRepresentationTypeLowQualityThumbnail = 1,
    /// A good one.
    QLThumbnailRepresentationTypeThumbnail = 2
};

/// A thumbnail.
API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default")))
@interface QLThumbnailRepresentation : NSObject
/// What kind it is.
@property (readonly, nonatomic) QLThumbnailRepresentationType type;
/// The thumbnail as a Core Graphics image.
@property (readonly, nonatomic) CGImageRef _Nonnull CGImage;
/// The thumbnail as a UIKit image.
@property (readonly, nonatomic, strong) UIImage *UIImage API_UNAVAILABLE(macos);
/// The thumbnail as an AppKit image.
@property (readonly, nonatomic, strong) NSImage * _Nonnull NSImage API_UNAVAILABLE(ios, tvos, watchos);
/// The part of the image that shows the document.
@property (readonly, nonatomic) CGRect contentRect API_AVAILABLE(ios(15.0), macos(12.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
