// Placeholder bodies for what AccessoryAccess declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AccessoryAccess/AccessoryAccess.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AccessoryAccess: %s is not implemented\n", name);
    abort();
}


@implementation AAUSBAccessory
- (nullable instancetype)initWithXPCRepresentation:(nonnull xpc_object_t)xpcRepresentation { Stop(__func__); }
- (uint64_t)registryID { Stop(__func__); }
- (NSData *)deviceDescriptorData { Stop(__func__); }
- (NSData *)configurationDescriptorData { Stop(__func__); }
- (nonnull xpc_object_t)createXPCRepresentation { Stop(__func__); }
- (void)openWithServiceQueue:(nullable dispatch_queue_t)serviceQueue completionHandler:(nonnull void (^)(IOUSBHostDevice * _Nonnull __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)closeWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AAUSBAccessoryManager
+ (AAUSBAccessoryManager *)sharedManager { Stop(__func__); }
- (void)registerListener:(nonnull id<AAUSBAccessoryListener>)listener withMatchingCriteria:(nonnull NSArray<AAUSBAccessoryMatchingCriteria *> *)matchingCriteria completionHandler:(nonnull void (^)(NSArray<AAUSBAccessory *> * _Nonnull __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)unregisterListener:(nonnull id<AAUSBAccessoryListener>)listener completionHandler:(nonnull void (^)(void))completionHandler { Stop(__func__); }
@end

@implementation AAUSBAccessoryMatchingCriteria
- (nullable instancetype)initWithDeviceMatchingDictionary:(nonnull NSDictionary<NSString *,id> *)dictionary { Stop(__func__); }
- (nullable instancetype)initWithDeviceMatchingDictionary:(NSDictionary<NSString *,id> * _Nullable)deviceMatchingDictionary interfaceMatchingDictionaries:(nonnull NSArray<NSDictionary<NSString *,id> *> *)interfaceMatchingDictionaries interfaceMatchingOption:(AAUSBAccessoryMatchingCriteriaInterfaceMatchingOption)interfaceMatchingOption { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end
