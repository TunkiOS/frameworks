#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKContainer;
@class CKOperationConfiguration;
@class CKOperationGroup;
typedef NSString *CKOperationID;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKOperation : NSOperation
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@property (copy, nonatomic, null_resettable) CKOperationConfiguration *configuration API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic, strong, nullable) CKOperationGroup *group API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, copy, nonatomic) CKOperationID _Nonnull operationID API_AVAILABLE(ios(9.3), macos(10.12), tvos(9.2), watchos(3.0));
@property (copy, nonatomic, nullable) void (^longLivedOperationWasPersistedBlock)(void) API_AVAILABLE(ios(9.3), macos(10.12), tvos(9.2), watchos(3.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface CKOperationConfiguration : NSObject
@property (strong, nullable) CKContainer *container;
@property (assign) NSQualityOfService qualityOfService;
@property (assign) BOOL allowsCellularAccess;
@property (getter=isLongLived, assign) BOOL longLived;
@property (assign) NSTimeInterval timeoutIntervalForRequest;
@property (assign) NSTimeInterval timeoutIntervalForResource;
@end

@interface CKOperation(CKOperationDeprecated)
@property (nonatomic, strong, nullable) CKContainer *container API_DEPRECATED("No longer supported.", ios(8.0, 11.0), macos(10.10, 10.13), tvos(9.0, 11.0), watchos(3.0, 4.0));
@property (assign, nonatomic) BOOL allowsCellularAccess API_DEPRECATED("No longer supported.", ios(8.0, 11.0), macos(10.10, 10.13), tvos(9.0, 11.0), watchos(3.0, 4.0));
@property (getter=isLongLived, assign, nonatomic) BOOL longLived API_DEPRECATED("No longer supported.", ios(9.3, 11.0), macos(10.12, 10.13), tvos(9.2, 11.0), watchos(3.0, 4.0));
@property (assign, nonatomic) NSTimeInterval timeoutIntervalForRequest API_DEPRECATED("No longer supported.", ios(10.0, 11.0), macos(10.12, 10.13), tvos(10.0, 11.0), watchos(3.0, 4.0));
@property (assign, nonatomic) NSTimeInterval timeoutIntervalForResource API_DEPRECATED("No longer supported.", ios(10.0, 11.0), macos(10.12, 10.13), tvos(10.0, 11.0), watchos(3.0, 4.0));
@end

#ifdef __cplusplus
}
#endif
