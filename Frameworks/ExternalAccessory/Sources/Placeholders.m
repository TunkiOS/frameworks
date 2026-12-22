// Placeholder bodies for what ExternalAccessory declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ExternalAccessory/ExternalAccessory.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ExternalAccessory: %s is not implemented\n", name);
    abort();
}


@implementation EAAccessory
- (BOOL)isConnected { Stop(__func__); }
- (NSUInteger)connectionID { Stop(__func__); }
- (NSString *)manufacturer { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (NSString *)modelNumber { Stop(__func__); }
- (NSString *)serialNumber { Stop(__func__); }
- (NSString *)firmwareRevision { Stop(__func__); }
- (NSString *)hardwareRevision { Stop(__func__); }
- (NSString *)dockType { Stop(__func__); }
- (NSArray<NSString *> *)protocolStrings { Stop(__func__); }
- (id<EAAccessoryDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<EAAccessoryDelegate>)value { Stop(__func__); }
@end

@implementation EAAccessoryManager
+ (nonnull EAAccessoryManager *)sharedAccessoryManager { Stop(__func__); }
- (void)registerForLocalNotifications { Stop(__func__); }
- (void)unregisterForLocalNotifications { Stop(__func__); }
- (NSArray<EAAccessory *> *)connectedAccessories { Stop(__func__); }
@end

@implementation EASession
- (nullable instancetype)initWithAccessory:(nonnull EAAccessory *)accessory forProtocol:(nonnull NSString *)protocolString { Stop(__func__); }
- (EAAccessory *)accessory { Stop(__func__); }
- (NSString *)protocolString { Stop(__func__); }
- (NSInputStream *)inputStream { Stop(__func__); }
- (NSOutputStream *)outputStream { Stop(__func__); }
@end
