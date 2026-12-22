#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSFileSystemBase.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(macos, ios, visionos, watchos, tvos)
@interface FSFileSystem : NSObject <FSFileSystemBase>
@end

#ifdef __cplusplus
}
#endif
