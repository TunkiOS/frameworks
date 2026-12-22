#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKOperationConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CKOperationGroupTransferSize : NSInteger;
typedef enum CKOperationGroupTransferSize CKOperationGroupTransferSize;

enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) CKOperationGroupTransferSize : NSInteger {
    CKOperationGroupTransferSizeUnknown,
    CKOperationGroupTransferSizeKilobytes,
    CKOperationGroupTransferSizeMegabytes,
    CKOperationGroupTransferSizeTensOfMegabytes,
    CKOperationGroupTransferSizeHundredsOfMegabytes,
    CKOperationGroupTransferSizeGigabytes,
    CKOperationGroupTransferSizeTensOfGigabytes,
    CKOperationGroupTransferSizeHundredsOfGigabytes
};

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface CKOperationGroup : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
@property (readonly, copy, nonatomic) NSString * _Nonnull operationGroupID;
@property (copy, null_resettable) CKOperationConfiguration *defaultConfiguration;
@property (copy, nullable) NSString *name;
@property (assign) NSUInteger quantity;
@property (assign) CKOperationGroupTransferSize expectedSendSize;
@property (assign) CKOperationGroupTransferSize expectedReceiveSize;
@end

#ifdef __cplusplus
}
#endif
