#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CNContact;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNContactProperty : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, atomic) CNContact * _Nonnull contact;
@property (readonly, copy, atomic) NSString * _Nonnull key;
@property (readonly, atomic, nullable) id value;
@property (readonly, copy, atomic, nullable) NSString *identifier;
@property (readonly, copy, atomic, nullable) NSString *label;
@end

#ifdef __cplusplus
}
#endif
