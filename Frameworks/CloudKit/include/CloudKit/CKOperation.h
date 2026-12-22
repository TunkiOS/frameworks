#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKContainer;
@class CKOperationConfiguration;
@class CKOperationGroup;
/// What tells an operation from others.
typedef NSString *CKOperationID;

#ifdef __cplusplus
extern "C" {
#endif

/// Something to do in the cloud. The subclasses say what.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKOperation : NSOperation
/// Makes an operation with the default configuration.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// How to do it.
@property (copy, nonatomic, null_resettable) CKOperationConfiguration *configuration API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The operations that it belongs to.
@property (nonatomic, strong, nullable) CKOperationGroup *group API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// What tells it from others.
@property (readonly, copy, nonatomic) CKOperationID _Nonnull operationID API_AVAILABLE(ios(9.3), macos(10.12), tvos(9.2), watchos(3.0));
/// Called when an operation can go on without the program.
@property (copy, nonatomic, nullable) void (^longLivedOperationWasPersistedBlock)(void) API_AVAILABLE(ios(9.3), macos(10.12), tvos(9.2), watchos(3.0));
@end

/// How to do an operation.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface CKOperationConfiguration : NSObject
/// The container, or nil for the program's own.
@property (strong, nullable) CKContainer *container;
/// How important it is.
@property (assign) NSQualityOfService qualityOfService;
/// Whether to use a mobile network.
@property (assign) BOOL allowsCellularAccess;
/// Whether to go on after the program ends.
@property (getter=isLongLived, assign) BOOL longLived;
/// How many seconds to wait for the next data.
@property (assign) NSTimeInterval timeoutIntervalForRequest;
/// How many seconds to wait for all of it.
@property (assign) NSTimeInterval timeoutIntervalForResource;
@end

/// What the configuration has now.
@interface CKOperation(CKOperationDeprecated)
/// The container, or nil for the program's own.
@property (nonatomic, strong, nullable) CKContainer *container API_DEPRECATED("No longer supported.", ios(8.0, 11.0), macos(10.10, 10.13), tvos(9.0, 11.0), watchos(3.0, 4.0));
/// Whether to use a mobile network.
@property (assign, nonatomic) BOOL allowsCellularAccess API_DEPRECATED("No longer supported.", ios(8.0, 11.0), macos(10.10, 10.13), tvos(9.0, 11.0), watchos(3.0, 4.0));
/// Whether to go on after the program ends.
@property (getter=isLongLived, assign, nonatomic) BOOL longLived API_DEPRECATED("No longer supported.", ios(9.3, 11.0), macos(10.12, 10.13), tvos(9.2, 11.0), watchos(3.0, 4.0));
/// How many seconds to wait for the next data.
@property (assign, nonatomic) NSTimeInterval timeoutIntervalForRequest API_DEPRECATED("No longer supported.", ios(10.0, 11.0), macos(10.12, 10.13), tvos(10.0, 11.0), watchos(3.0, 4.0));
/// How many seconds to wait for all of it.
@property (assign, nonatomic) NSTimeInterval timeoutIntervalForResource API_DEPRECATED("No longer supported.", ios(10.0, 11.0), macos(10.12, 10.13), tvos(10.0, 11.0), watchos(3.0, 4.0));
@end

#ifdef __cplusplus
}
#endif
