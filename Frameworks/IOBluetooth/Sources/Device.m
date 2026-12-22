#import "Bridge.h"

// Another device, by its address. Its properties are what the controller knows of it when they are asked for; a
// device that was never seen has only the address.

/// Tells the target of the end of something it asked for, after the call that asked has returned.
static void Tell(id target, SEL selector, IOBluetoothDevice *device, IOReturn status) {
    if (![target respondsToSelector:selector]) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        ((void (*)(id, SEL, IOBluetoothDevice *, IOReturn))[target methodForSelector:selector])(target, selector, device, status);
    });
}

@implementation IOBluetoothDevice

+ (instancetype)deviceWithKnownAddress:(NSString *)address {
    static NSMutableDictionary<NSString *, IOBluetoothDevice *> *devices;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ devices = [NSMutableDictionary new]; });
    @synchronized(devices) {
        IOBluetoothDevice *device = devices[address];
        if (!device) {
            device = [IOBluetoothDevice new];
            BTAddressBytes(address, device->mAddress.data);
            devices[address] = device;
        }
        return device;
    }
}

+ (instancetype)deviceWithAddress:(const BluetoothDeviceAddress *)address {
    return address ? [self deviceWithKnownAddress:BTAddressText(address->data, @"-")] : nil;
}

+ (instancetype)withAddress:(const BluetoothDeviceAddress *)address { return [self deviceWithAddress:address]; }

+ (instancetype)deviceWithAddressString:(NSString *)address {
    NSString *known = address ? BTAddress(address) : nil;
    return known ? [self deviceWithKnownAddress:known] : nil;
}

+ (instancetype)withDeviceRef:(IOBluetoothDeviceRef)deviceRef { return (__bridge IOBluetoothDevice *)(void *)deviceRef; }
- (IOBluetoothDeviceRef)getDeviceRef { return (IOBluetoothDeviceRef)(__bridge void *)self; }

+ (NSArray *)devicesWithAddresses:(NSArray *)addresses {
    NSMutableArray *devices = [NSMutableArray array];
    for (NSString *address in addresses) [devices addObject:[self deviceWithKnownAddress:address]];
    return devices;
}

+ (NSArray *)pairedDevices { return [self devicesWithAddresses:BTDevices(NO)]; }
+ (NSArray *)favoriteDevices { return [self devicesWithAddresses:BTDevices(YES)]; }
// No record is kept of when devices were used.
+ (NSArray *)recentDevices:(unsigned long)numDevices { return @[]; }
- (NSDate *)recentAccessDate { return nil; }

#pragma mark Properties

- (NSDictionary *)known { return BTDevice(self.addressString); }

- (const BluetoothDeviceAddress *)getAddress { return &mAddress; }
- (NSString *)addressString { return BTAddressText(mAddress.data, @"-"); }
- (NSString *)getAddressString { return self.addressString; }
- (NSString *)name { return self.known[@"name"]; }
- (NSString *)getName { return self.name; }
- (NSString *)nameOrAddress { return self.name ?: self.addressString; }
- (NSString *)getNameOrAddress { return self.nameOrAddress; }
- (NSString *)description { return [NSString stringWithFormat:@"<IOBluetoothDevice %p %@>", self, self.addressString]; }

- (BluetoothClassOfDevice)classOfDevice { return [self.known[@"class"] unsignedIntValue]; }
- (BluetoothClassOfDevice)getClassOfDevice { return self.classOfDevice; }
- (BluetoothServiceClassMajor)serviceClassMajor { return self.classOfDevice >> 13 & 0x7FF; }
- (BluetoothServiceClassMajor)getServiceClassMajor { return self.serviceClassMajor; }
- (BluetoothDeviceClassMajor)deviceClassMajor { return self.classOfDevice >> 8 & 0x1F; }
- (BluetoothDeviceClassMajor)getDeviceClassMajor { return self.deviceClassMajor; }
- (BluetoothDeviceClassMinor)deviceClassMinor { return self.classOfDevice >> 2 & 0x3F; }
- (BluetoothDeviceClassMinor)getDeviceClassMinor { return self.deviceClassMinor; }

- (BOOL)isPaired { return [self.known[@"paired"] boolValue]; }
- (BOOL)isConnected { return [self.known[@"connected"] boolValue]; }
- (BOOL)isIncoming { return NO; }
- (BOOL)isFavorite { return [self.known[@"favorite"] boolValue]; }
- (IOReturn)addToFavorites { return kIOReturnUnsupported; }
- (IOReturn)removeFromFavorites { return kIOReturnUnsupported; }

// 127 is no reading.
- (BluetoothHCIRSSIValue)RSSI {
    NSNumber *signal = self.known[@"signal"];
    return signal ? signal.charValue : 127;
}
- (BluetoothHCIRSSIValue)rawRSSI { return self.RSSI; }

// What the controller doesn't tell.
- (NSDate *)lastNameUpdate { return nil; }
- (NSDate *)getLastNameUpdate { return nil; }
- (NSDate *)getLastInquiryUpdate { return nil; }
- (NSDate *)getLastServicesUpdate { return nil; }
- (BluetoothPageScanRepetitionMode)getPageScanRepetitionMode { return 0; }
- (BluetoothPageScanPeriodMode)getPageScanPeriodMode { return 0; }
- (BluetoothPageScanMode)getPageScanMode { return 0; }
- (BluetoothClockOffset)getClockOffset { return 0; }
- (BluetoothConnectionHandle)connectionHandle { return kBluetoothConnectionHandleNone; }
- (BluetoothConnectionHandle)getConnectionHandle { return self.connectionHandle; }
- (BluetoothLinkType)getLinkType { return kBluetoothLinkTypeNone; }
- (BluetoothHCIEncryptionMode)getEncryptionMode { return kEncryptionDisabled; }

#pragma mark Connections

- (IOReturn)openConnection { return BTSetConnected(YES, self.addressString); }
- (IOReturn)closeConnection { return BTSetConnected(NO, self.addressString); }

- (IOReturn)openConnection:(id)target {
    if (!target) return [self openConnection];
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        Tell(target, @selector(connectionComplete:status:), self, [self openConnection]);
    });
    return kIOReturnSuccess;
}

- (IOReturn)openConnection:(id)target withPageTimeout:(BluetoothHCIPageTimeout)timeout authenticationRequired:(BOOL)authenticationRequired {
    return [self openConnection:target];
}

- (IOReturn)remoteNameRequest:(id)target {
    IOReturn status = self.known ? kIOReturnSuccess : kIOReturnNoDevice;
    if (!target) return status;
    Tell(target, @selector(remoteNameRequestComplete:status:), self, status);
    return kIOReturnSuccess;
}

- (IOReturn)remoteNameRequest:(id)target withPageTimeout:(BluetoothHCIPageTimeout)timeout { return [self remoteNameRequest:target]; }

- (IOReturn)requestAuthentication { return kIOReturnUnsupported; }
- (IOReturn)setSupervisionTimeout:(UInt16)timeout { return kIOReturnUnsupported; }

// Nothing watches for connections.
+ (IOBluetoothUserNotification *)registerForConnectNotifications:(id)observer selector:(SEL)selector { return nil; }
- (IOBluetoothUserNotification *)registerForDisconnectNotification:(id)observer selector:(SEL)selector { return nil; }

#pragma mark Services

// The controller has the services' identifiers and no more, so a record has only that.
- (NSArray *)services {
    NSArray *uuids = self.known[@"services"];
    if (uuids.count == 0) return nil;
    NSMutableArray *records = [NSMutableArray array];
    for (NSData *uuid in uuids) {
        IOBluetoothSDPDataElement *classes = [IOBluetoothSDPDataElement withElementValue:@[ [IOBluetoothSDPUUID uuidWithData:uuid] ]];
        [records addObject:[IOBluetoothSDPServiceRecord withServiceDictionary:@{@1 : classes} device:self]];
    }
    return records;
}

- (NSArray *)getServices { return self.services; }

- (IOBluetoothSDPServiceRecord *)getServiceRecordForUUID:(IOBluetoothSDPUUID *)uuid {
    if (!uuid) return nil;
    for (IOBluetoothSDPServiceRecord *record in self.services) {
        if ([record matchesUUIDArray:@[ uuid ]]) return record;
    }
    return nil;
}

// The controller asked for the services when it connected.
- (IOReturn)performSDPQuery:(id)target {
    Tell(target, @selector(sdpQueryComplete:status:), self, self.known ? kIOReturnSuccess : kIOReturnNoDevice);
    return kIOReturnSuccess;
}

- (IOReturn)performSDPQuery:(id)target uuids:(NSArray *)uuidArray { return [self performSDPQuery:target]; }

- (IOBluetoothSDPServiceRecord *)handsFreeAudioGatewayServiceRecord {
    return [self getServiceRecordForUUID:[IOBluetoothSDPUUID uuid16:kBluetoothSDPUUID16ServiceClassHandsFreeAudioGateway]];
}
- (IOBluetoothSDPServiceRecord *)handsFreeDeviceServiceRecord {
    return [self getServiceRecordForUUID:[IOBluetoothSDPUUID uuid16:kBluetoothSDPUUID16ServiceClassHandsFree]];
}
- (BOOL)isHandsFreeAudioGateway { return self.handsFreeAudioGatewayServiceRecord != nil; }
- (BOOL)isHandsFreeDevice { return self.handsFreeDeviceServiceRecord != nil; }
- (NSString *)handsFreeAudioGatewayDriverID { return nil; }
- (NSString *)handsFreeDeviceDriverID { return nil; }

#pragma mark Channels, which can't be opened

- (IOReturn)openL2CAPChannelSync:(IOBluetoothL2CAPChannel **)newChannel withPSM:(BluetoothL2CAPPSM)psm delegate:(id)channelDelegate {
    if (newChannel) *newChannel = nil;
    return kIOReturnUnsupported;
}
- (IOReturn)openL2CAPChannelAsync:(IOBluetoothL2CAPChannel **)newChannel withPSM:(BluetoothL2CAPPSM)psm delegate:(id)channelDelegate {
    return [self openL2CAPChannelSync:newChannel withPSM:psm delegate:channelDelegate];
}
- (IOReturn)openL2CAPChannel:(BluetoothL2CAPPSM)psm findExisting:(BOOL)findExisting newChannel:(IOBluetoothL2CAPChannel **)newChannel {
    return [self openL2CAPChannelSync:newChannel withPSM:psm delegate:nil];
}
- (IOReturn)openL2CAPChannelSync:(IOBluetoothL2CAPChannel **)newChannel
                         withPSM:(BluetoothL2CAPPSM)psm
               withConfiguration:(NSDictionary *)channelConfiguration
                        delegate:(id)channelDelegate {
    return [self openL2CAPChannelSync:newChannel withPSM:psm delegate:channelDelegate];
}
- (IOReturn)openL2CAPChannelAsync:(IOBluetoothL2CAPChannel **)newChannel
                          withPSM:(BluetoothL2CAPPSM)psm
                withConfiguration:(NSDictionary *)channelConfiguration
                         delegate:(id)channelDelegate {
    return [self openL2CAPChannelSync:newChannel withPSM:psm delegate:channelDelegate];
}
- (IOReturn)sendL2CAPEchoRequest:(void *)data length:(UInt16)length { return kIOReturnUnsupported; }

- (IOReturn)openRFCOMMChannelSync:(IOBluetoothRFCOMMChannel **)channel withChannelID:(BluetoothRFCOMMChannelID)channelID delegate:(id)delegate {
    if (channel) *channel = nil;
    return kIOReturnUnsupported;
}
- (IOReturn)openRFCOMMChannelAsync:(IOBluetoothRFCOMMChannel **)channel withChannelID:(BluetoothRFCOMMChannelID)channelID delegate:(id)delegate {
    return [self openRFCOMMChannelSync:channel withChannelID:channelID delegate:delegate];
}
- (IOReturn)openRFCOMMChannel:(BluetoothRFCOMMChannelID)channelID channel:(IOBluetoothRFCOMMChannel **)channel {
    return [self openRFCOMMChannelSync:channel withChannelID:channelID delegate:nil];
}

#pragma mark Archives

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeObject:self.addressString forKey:@"address"]; }

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSString *address = [coder decodeObjectOfClass:[NSString class] forKey:@"address"];
    return self = [IOBluetoothDevice deviceWithAddressString:address];
}

- (id)awakeAfterUsingCoder:(NSCoder *)coder { return self; }

@end
