#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <UniformTypeIdentifiers/UTType.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0))
@interface HKAttachment : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy) NSUUID * _Nonnull identifier;
@property (readonly, copy) NSString * _Nonnull name;
@property (readonly, copy) UTType * _Nonnull contentType;
@property (readonly, assign) NSInteger size;
@property (readonly, copy) NSDate * _Nonnull creationDate;
@property (readonly, copy, nullable) NSDictionary<NSString *,id> *metadata;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
