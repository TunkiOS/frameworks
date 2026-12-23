#import "Bridge.h"

#pragma mark Addresses

NSString *IOBluetoothNSStringFromDeviceAddress(const BluetoothDeviceAddress *address) {
    return address ? BTAddressText(address->data, @"-") : nil;
}

NSString *IOBluetoothNSStringFromDeviceAddressColon(const BluetoothDeviceAddress *address) {
    return address ? BTAddressText(address->data, @":") : nil;
}

IOReturn IOBluetoothNSStringToDeviceAddress(NSString *text, BluetoothDeviceAddress *address) {
    return text && address && BTAddressBytes(text, address->data) ? kIOReturnSuccess : kIOReturnBadArgument;
}

#pragma mark Files

Boolean IOBluetoothIsFileAppleDesignatedPIMData(NSString *name) { return name && BTIsPersonalInformation(name); }

NSString *IOBluetoothGetUniqueFileNameAndPath(NSString *name, NSString *path) {
    return name && path ? [path stringByAppendingPathComponent:BTUniqueName(name, path)] : nil;
}

#pragma mark Devices that aren't here

long IOBluetoothNumberOfAvailableHIDDevices(void) { return 0; }
long IOBluetoothNumberOfPointingHIDDevices(void) { return 0; }
long IOBluetoothNumberOfKeyboardHIDDevices(void) { return 0; }
long IOBluetoothNumberOfTabletHIDDevices(void) { return 0; }
long IOBluetoothFindNumberOfRegistryEntriesOfClassName(const char *deviceType) { return 0; }
void IOBluetoothIgnoreHIDDevice(IOBluetoothDeviceRef device) {}
void IOBluetoothRemoveIgnoredHIDDevice(IOBluetoothDeviceRef device) {}
IOReturn IOBluetoothAddSCOAudioDevice(IOBluetoothDeviceRef device, CFDictionaryRef configuration) { return kIOReturnUnsupported; }
IOReturn IOBluetoothRemoveSCOAudioDevice(IOBluetoothDeviceRef device) { return kIOReturnUnsupported; }

IOBluetoothUserNotificationRef IOBluetoothL2CAPChannelRegisterForChannelCloseNotification(IOBluetoothL2CAPChannelRef channel,
                                                                                        IOBluetoothUserNotificationCallback callback,
                                                                                        void *context) {
    if (!channel || !callback) return NULL;
    id wanted = (__bridge id)(void *)channel;
    IOBluetoothUserNotification *notification = [IOBluetoothUserNotification
        notificationFor:BTOccasionChannelClose
                calling:^(IOBluetoothUserNotification *notification, id object) {
                    callback(context, (__bridge void *)notification, (__bridge void *)object);
                }
               matching:^(id object) { return (BOOL)(object == wanted); }];
    return (__bridge void *)notification;
}
void IOBluetoothUserNotificationUnregister(IOBluetoothUserNotificationRef notification) {
    [(__bridge IOBluetoothUserNotification *)(void *)notification unregister];
}

#pragma mark Preferences

// The SDK's headers don't declare these, but the library exports them and tools that switch Bluetooth call them.
int IOBluetoothPreferenceGetControllerPowerState(void) { return [BTController()[@"powered"] boolValue]; }
void IOBluetoothPreferenceSetControllerPowerState(int state) { BTSetPowered(state != 0); }
int IOBluetoothPreferencesAvailable(void) { return BTController() != nil; }
