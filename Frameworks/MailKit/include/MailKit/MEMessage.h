#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class MEEmailAddress;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MEMessageState : NSInteger;
typedef enum MEMessageState MEMessageState;

enum API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos) MEMessageState : NSInteger {
    MEMessageStateReceived = 0,
    MEMessageStateDraft = 1,
    MEMessageStateSending = 2
};
enum __attribute__((enum_extensibility(open))) MEMessageEncryptionState : NSInteger;
typedef enum MEMessageEncryptionState MEMessageEncryptionState;

enum API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos) MEMessageEncryptionState : NSInteger {
    MEMessageEncryptionStateUnknown = 0,
    MEMessageEncryptionStateNotEncrypted = 1,
    MEMessageEncryptionStateEncrypted = 2
};

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos)
@interface MEMessage : NSObject <NSSecureCoding>
@property (readonly, assign, nonatomic) MEMessageState state;
@property (readonly, assign, nonatomic) MEMessageEncryptionState encryptionState;
@property (readonly, copy, nonatomic) NSString * _Nonnull subject;
@property (readonly, copy, nonatomic) MEEmailAddress * _Nonnull fromAddress;
@property (readonly, copy, nonatomic) NSArray<MEEmailAddress *> * _Nonnull toAddresses;
@property (readonly, copy, nonatomic) NSArray<MEEmailAddress *> * _Nonnull ccAddresses;
@property (readonly, copy, nonatomic) NSArray<MEEmailAddress *> * _Nonnull bccAddresses;
@property (readonly, copy, nonatomic) NSArray<MEEmailAddress *> * _Nonnull replyToAddresses;
@property (readonly, copy, nonatomic) NSArray<MEEmailAddress *> * _Nonnull allRecipientAddresses;
@property (readonly, copy, nonatomic, nullable) NSDate *dateSent __attribute__((swift_private));
@property (readonly, copy, nonatomic, nullable) NSDate *dateReceived __attribute__((swift_private));
@property (readonly, copy, nonatomic, nullable) NSDictionary<NSString *,NSArray<NSString *> *> *headers;
@property (readonly, copy, nonatomic, nullable) NSData *rawData;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
