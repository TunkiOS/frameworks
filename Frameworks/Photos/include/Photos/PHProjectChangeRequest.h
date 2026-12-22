#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Photos/PHChangeRequest.h>

@class NSImage;
@class PHAsset;
@class PHProject;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst)
@interface PHProjectChangeRequest : PHChangeRequest
- (nonnull instancetype)initWithProject:(nonnull PHProject *)project API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst);
@property (readwrite, copy, nonatomic) NSString * _Nonnull title;
@property (readwrite, copy, nonatomic) NSData * _Nonnull projectExtensionData;
- (void)setKeyAsset:(nullable PHAsset *)keyAsset API_DEPRECATED("No longer supported.", macos(10.13, 10.14)) API_UNAVAILABLE(ios, macCatalyst, tvos);
- (void)setProjectPreviewImage:(nonnull NSImage *)previewImage API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, tvos, macCatalyst);
- (void)removeAssets:(nonnull id<NSFastEnumeration>)assets API_AVAILABLE(macos(10.14)) __attribute__((swift_private)) API_UNAVAILABLE(ios, tvos, macCatalyst);
@end

#ifdef __cplusplus
}
#endif
