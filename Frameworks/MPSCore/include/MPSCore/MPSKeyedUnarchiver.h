#pragma once
#include <os/availability.h>
#import <MPSCore/MPSCoreTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSKeyedUnarchiver : NSKeyedUnarchiver <MPSDeviceProvider>
+ (nullable id)unarchivedObjectOfClasses:(NSSet<Class> * _Nonnull)classes fromData:(NSData * _Nonnull)data device:(id<MTLDevice> _Nonnull)device error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
+ (nullable id)unarchivedObjectOfClass:(Class _Nonnull)cls fromData:(NSData * _Nonnull)data device:(id<MTLDevice> _Nonnull)device error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (nonnull instancetype)initForReadingFromData:(NSData * _Nonnull)data device:(id<MTLDevice> _Nonnull)device error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (id<MTLDevice> _Nonnull)mpsMTLDevice;
+ (nullable id)unarchivedObjectOfClasses:(NSSet<Class> * _Nonnull)classes fromData:(NSData * _Nonnull)data error:(NSError * _Nullable * _Nullable)error __attribute__((unavailable));
+ (nullable id)unarchivedObjectOfClass:(Class _Nonnull)cls fromData:(NSData * _Nonnull)data error:(NSError * _Nullable * _Nullable)error __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initForReadingFromData:(NSData * _Nonnull)data error:(NSError * _Nullable * _Nullable)error __attribute__((unavailable));
+ (nullable id)unarchiveObjectWithData:(NSData * _Nonnull)data __attribute__((unavailable));
+ (nullable id)unarchiveObjectWithData:(NSData * _Nonnull)data device:(id<MTLDevice> _Nonnull)device API_DEPRECATED("No longer supported.", macos(10.13.4, 10.14), ios(11.3, 12.0), tvos(11.3, 12.0)) API_UNAVAILABLE(macCatalyst);
+ (nullable id)unarchiveTopLevelObjectWithData:(NSData * _Nonnull)data error:(NSError * _Nullable * _Nullable)error __attribute__((unavailable));
+ (nullable id)unarchiveTopLevelObjectWithData:(NSData * _Nonnull)data device:(id<MTLDevice> _Nonnull)device error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(10.13.4, 10.14), ios(11.3, 12.0), tvos(11.3, 12.0)) API_UNAVAILABLE(macCatalyst);
+ (nullable id)unarchiveObjectWithFile:(NSString * _Nonnull)path __attribute__((unavailable));
- (nonnull instancetype)initForReadingWithData:(NSData * _Nonnull)data __attribute__((unavailable));
+ (nullable id)unarchiveObjectWithFile:(NSString * _Nonnull)path device:(id<MTLDevice> _Nonnull)device API_DEPRECATED("No longer supported.", macos(10.13.4, 10.14), ios(11.3, 12.0), tvos(11.3, 12.0)) API_UNAVAILABLE(macCatalyst);
- (nullable instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device API_DEPRECATED("No longer supported.", macos(10.13.4, 10.14), ios(11.3, 12.0), tvos(11.3, 12.0)) API_UNAVAILABLE(macCatalyst);
- (nonnull instancetype)initForReadingWithData:(NSData * _Nonnull)data device:(id<MTLDevice> _Nonnull)device API_DEPRECATED("No longer supported.", macos(10.13.4, 10.14), ios(11.3, 12.0), tvos(11.3, 12.0)) API_UNAVAILABLE(macCatalyst);
@end

#ifdef __cplusplus
}
#endif
