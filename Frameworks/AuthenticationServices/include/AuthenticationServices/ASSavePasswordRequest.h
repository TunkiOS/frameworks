#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASCredentialServiceIdentifier.h>
#import <AuthenticationServices/ASPasswordCredential.h>
#import <AuthenticationServices/ASGeneratedPasswordKind.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ASSavePasswordRequestEvent : NSInteger;
typedef enum ASSavePasswordRequestEvent ASSavePasswordRequestEvent;

enum API_AVAILABLE(ios(26.2), visionos(26.2)) API_UNAVAILABLE(macos, tvos, watchos) __attribute__((swift_name("ASSavePasswordRequest.Event"))) ASSavePasswordRequestEvent : NSInteger {
    ASSavePasswordRequestEventUserInitiated,
    ASSavePasswordRequestEventFormDidDisappear,
    ASSavePasswordRequestEventGeneratedPasswordFilled
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.2), visionos(26.2)) API_UNAVAILABLE(macos, tvos, watchos)
@interface ASSavePasswordRequest : NSObject <NSCopying, NSSecureCoding>
@property (readonly, nonatomic) ASCredentialServiceIdentifier * _Nonnull serviceIdentifier;
@property (readonly, nonatomic) ASPasswordCredential * _Nonnull credential;
@property (readonly, nonatomic, nullable) NSString *title;
@property (readonly, nonatomic) NSString * _Nonnull sessionID;
@property (readonly, nonatomic) ASSavePasswordRequestEvent event;
@property (readonly, nonatomic, nullable) ASGeneratedPasswordKind passwordKind;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier credential:(nonnull ASPasswordCredential *)credential sessionID:(nonnull NSString *)sessionID event:(ASSavePasswordRequestEvent)event;
- (nonnull instancetype)initWithServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier credential:(nonnull ASPasswordCredential *)credential title:(nullable NSString *)title sessionID:(nonnull NSString *)sessionID event:(ASSavePasswordRequestEvent)event;
- (nonnull instancetype)initWithServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier credential:(nonnull ASPasswordCredential *)credential sessionID:(nonnull NSString *)sessionID event:(ASSavePasswordRequestEvent)event passwordKind:(nullable ASGeneratedPasswordKind)passwordKind;
- (nonnull instancetype)initWithServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier credential:(nonnull ASPasswordCredential *)credential title:(nullable NSString *)title sessionID:(nonnull NSString *)sessionID event:(ASSavePasswordRequestEvent)event passwordKind:(nullable ASGeneratedPasswordKind)passwordKind;
@end

#ifdef __cplusplus
}
#endif
