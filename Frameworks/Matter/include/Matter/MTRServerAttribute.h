#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRBaseClusters.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRServerAttribute : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nullable instancetype)initReadonlyAttributeWithID:(nonnull NSNumber *)attributeID initialValue:(nonnull NSDictionary<NSString *,id> *)value requiredPrivilege:(MTRAccessControlEntryPrivilege)requiredPrivilege;
- (BOOL)setValue:(nonnull NSDictionary<NSString *,id> *)value;
+ (nonnull MTRServerAttribute *)newFeatureMapAttributeWithInitialValue:(nonnull NSNumber *)value;
@property (readonly, copy, atomic) NSNumber * _Nonnull attributeID;
@property (readonly, copy, atomic) NSDictionary<NSString *,id> * _Nonnull value;
@property (readonly, assign, atomic) MTRAccessControlEntryPrivilege requiredReadPrivilege;
@property (readonly, getter=isWritable, assign, atomic) BOOL writable;
@end

#ifdef __cplusplus
}
#endif
