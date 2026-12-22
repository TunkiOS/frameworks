#pragma once
#include <os/availability.h>
#import <CloudKit/CKOperation.h>

@class CKDatabase;

#ifdef __cplusplus
extern "C" {
#endif

/// Something to do with a database. The subclasses say what.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKDatabaseOperation : CKOperation
/// The database, or nil for the user's private one.
@property (nonatomic, strong, nullable) CKDatabase *database;
@end

#ifdef __cplusplus
}
#endif
