#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

@class ASCredentialServiceIdentifier;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos)
@protocol ASCredentialIdentity <NSObject>
@property (readonly, nonatomic, strong) ASCredentialServiceIdentifier * _Nonnull serviceIdentifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull user;
@property (readonly, copy, nonatomic, nullable) NSString *recordIdentifier;
@property (nonatomic) NSInteger rank;
@end

#ifdef __cplusplus
}
#endif
