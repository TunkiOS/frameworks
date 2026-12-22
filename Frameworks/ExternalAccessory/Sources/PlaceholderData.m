// The constants ExternalAccessory exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <ExternalAccessory/ExternalAccessory.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const EAAccessoryDidConnectNotification = @"EAAccessoryDidConnectNotification";
NSString *const EAAccessoryDidDisconnectNotification = @"EAAccessoryDidDisconnectNotification";
NSString *const EAAccessoryKey = @"EAAccessoryKey";
NSString *const _Nonnull EABluetoothAccessoryPickerErrorDomain = @"EABluetoothAccessoryPickerErrorDomain";
