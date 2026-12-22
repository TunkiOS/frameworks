#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class PHPhotoLibrary;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(8), tvos(10))
@interface PHObject : NSObject <NSCopying>
@property (readonly, copy, nonatomic) NSString * _Nonnull localIdentifier;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(8), tvos(10))
@interface PHObjectPlaceholder : PHObject
@end

#ifdef __cplusplus
}
#endif
