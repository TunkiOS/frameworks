#pragma once
#import <Foundation/NSObject.h>
#import <Foundation/NSObjCRuntime.h>
#import <uuid/uuid.h>

#ifdef __OBJC__
#pragma clang assume_nonnull begin
API_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0))
@interface NSUUID : NSObject <NSCopying, NSSecureCoding>
+ (instancetype)UUID __attribute__((swift_name("uuid()")));
- (instancetype)init __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithUUIDString:(NSString *)string;
- (instancetype)initWithUUIDBytes:(const uuid_t _Nullable)bytes;
- (void)getUUIDBytes:(uuid_t _Nonnull)uuid;
- (NSComparisonResult)compare:(NSUUID *)otherUUID API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0));
@property (readonly, copy) NSString *UUIDString;
@end
#pragma clang assume_nonnull end
#endif
