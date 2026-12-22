#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ASAuthorizationPublicKeyCredentialLargeBlobAssertionOperation : NSInteger;
typedef enum ASAuthorizationPublicKeyCredentialLargeBlobAssertionOperation ASAuthorizationPublicKeyCredentialLargeBlobAssertionOperation;

enum API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_private)) ASAuthorizationPublicKeyCredentialLargeBlobAssertionOperation : NSInteger {
    ASAuthorizationPublicKeyCredentialLargeBlobAssertionOperationRead,
    ASAuthorizationPublicKeyCredentialLargeBlobAssertionOperationWrite
};

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASAuthorizationPublicKeyCredentialLargeBlobAssertionInput : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithOperation:(ASAuthorizationPublicKeyCredentialLargeBlobAssertionOperation)operation;
@property (readonly, nonatomic) ASAuthorizationPublicKeyCredentialLargeBlobAssertionOperation operation;
@property (nonatomic, nullable) NSData *dataToWrite;
@end

#ifdef __cplusplus
}
#endif
