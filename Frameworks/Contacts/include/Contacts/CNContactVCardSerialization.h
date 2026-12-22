#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@protocol CNKeyDescriptor;
@class CNContact;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNContactVCardSerialization : NSObject
+ (nonnull id<CNKeyDescriptor>)descriptorForRequiredKeys;
+ (nullable NSData *)dataWithContacts:(nonnull NSArray<CNContact *> *)contacts error:(NSError * _Nullable * _Nullable)error;
+ (nullable NSArray<CNContact *> *)contactsWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
