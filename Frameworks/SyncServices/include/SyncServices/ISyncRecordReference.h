#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SyncServices/ISyncCommon.h>
#import <SyncServices/ISyncRecordSnapshot.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default")))
@interface ISyncRecordReference : NSObject <NSCoding>
@end

#ifdef __cplusplus
}
#endif
