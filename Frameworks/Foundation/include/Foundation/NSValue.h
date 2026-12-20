#pragma once
#import <Foundation/NSObject.h>
#import <Foundation/NSObjCRuntime.h>

#ifdef __OBJC__
#pragma clang assume_nonnull begin
@interface NSValue : NSObject <NSCopying, NSSecureCoding>
- (void)getValue:(void *)value size:(NSUInteger)size API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
@property (readonly) const char *objCType __attribute__((objc_returns_inner_pointer));
- (instancetype)initWithBytes:(const void *)value objCType:(const char *)type __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder *)coder __attribute__((objc_designated_initializer));
@end

@interface NSValue (NSValueCreation)
+ (NSValue *)valueWithBytes:(const void *)value objCType:(const char *)type __attribute__((swift_name("value(bytes:objCType:)")));
+ (NSValue *)value:(const void *)value withObjCType:(const char *)type __attribute__((swift_name("value(_:withObjCType:)")));
@end

@interface NSValue (NSValueExtensionMethods)
+ (NSValue *)valueWithNonretainedObject:(nullable id)anObject __attribute__((swift_name("value(nonretainedObject:)")));
@property (nullable, readonly) id nonretainedObjectValue;
+ (NSValue *)valueWithPointer:(nullable const void *)pointer __attribute__((swift_name("value(pointer:)")));
@property (nullable, readonly) void *pointerValue;
- (BOOL)isEqualToValue:(NSValue *)value;
@end

@interface NSValue (NSDeprecated)
- (void)getValue:(void *)value API_DEPRECATED_WITH_REPLACEMENT("getValue:size:", macos(10.0, API_TO_BE_DEPRECATED), ios(2.0, API_TO_BE_DEPRECATED), watchos(2.0, API_TO_BE_DEPRECATED), tvos(9.0, API_TO_BE_DEPRECATED));
@end
#pragma clang assume_nonnull end
#endif
