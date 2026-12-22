#pragma once
#include <os/availability.h>
#import <CloudKit/CKOperation.h>

@class CKDatabase;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKDatabaseOperation : CKOperation
@property (nonatomic, strong, nullable) CKDatabase *database;
@end

#ifdef __cplusplus
}
#endif
