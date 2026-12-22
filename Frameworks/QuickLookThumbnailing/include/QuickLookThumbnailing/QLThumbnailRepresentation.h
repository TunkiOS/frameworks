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

enum API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) __attribute__((swift_name("QLThumbnailRepresentation.RepresentationType"))) QLThumbnailRepresentationType : NSInteger {
    QLThumbnailRepresentationTypeIcon = 0,
    QLThumbnailRepresentationTypeLowQualityThumbnail = 1,
    QLThumbnailRepresentationTypeThumbnail = 2
};

API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default")))
@interface QLThumbnailRepresentation : NSObject
@property (readonly, nonatomic) QLThumbnailRepresentationType type;
@property (readonly, nonatomic) CGImageRef _Nonnull CGImage;
@property (readonly, nonatomic, strong) UIImage *UIImage API_UNAVAILABLE(macos);
@property (readonly, nonatomic, strong) NSImage * _Nonnull NSImage API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, nonatomic) CGRect contentRect API_AVAILABLE(ios(15.0), macos(12.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
