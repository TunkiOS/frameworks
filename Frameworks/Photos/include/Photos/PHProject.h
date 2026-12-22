#pragma once
#include <os/availability.h>
#import <Photos/PHObject.h>
#import <Photos/PHCollection.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst)
@interface PHProject : PHAssetCollection
@property (readonly, nonatomic) NSData * _Nonnull projectExtensionData;
@property (readonly, nonatomic) BOOL hasProjectPreview;
@end

#ifdef __cplusplus
}
#endif
