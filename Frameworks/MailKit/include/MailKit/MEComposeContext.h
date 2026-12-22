#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class MEMessage;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MEComposeUserAction : NSInteger;
typedef enum MEComposeUserAction MEComposeUserAction;

enum API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos) MEComposeUserAction : NSInteger {
    MEComposeUserActionNewMessage = 1,
    MEComposeUserActionReply = 2,
    MEComposeUserActionReplyAll = 3,
    MEComposeUserActionForward = 4
};

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos)
@interface MEComposeContext : NSObject
@property (readonly, nonatomic, strong) NSUUID * _Nonnull contextID;
@property (readonly, nonatomic, strong, nullable) MEMessage *originalMessage;
@property (readonly, nonatomic) MEComposeUserAction action;
@property (readonly, assign, nonatomic) BOOL isEncrypted;
@property (readonly, assign, nonatomic) BOOL shouldEncrypt;
@property (readonly, assign, nonatomic) BOOL isSigned;
@property (readonly, assign, nonatomic) BOOL shouldSign;
@end

#ifdef __cplusplus
}
#endif
