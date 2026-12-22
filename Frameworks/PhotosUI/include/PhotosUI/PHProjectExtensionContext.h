#pragma once
#include <os/availability.h>
#import <Foundation/NSExtensionContext.h>

@class PHAsset;
@class PHPhotoLibrary;
@class PHProject;
@class PHProjectInfo;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13))
@interface PHProjectExtensionContext : NSExtensionContext
@property (readonly, nonatomic) PHPhotoLibrary * _Nonnull photoLibrary;
@property (readonly, nonatomic) PHProject * _Nonnull project;
- (void)showEditorForAsset:(nonnull PHAsset *)asset API_AVAILABLE(macos(10.14));
- (nonnull NSProgress *)updatedProjectInfoFromProjectInfo:(nullable PHProjectInfo *)existingProjectInfo completion:(nonnull void (^)(PHProjectInfo * _Nullable))completion API_AVAILABLE(macos(10.14));
@end

#ifdef __cplusplus
}
#endif
