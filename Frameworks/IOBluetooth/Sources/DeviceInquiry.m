#import "Bridge.h"

// A search for devices, which tells its delegate of each on the main thread.

@implementation IOBluetoothDeviceInquiry {
    __unsafe_unretained id _delegate;
    IOBluetoothDeviceSearchTypes _searchType;
    id _inquiry;
}

+ (instancetype)inquiryWithDelegate:(id)delegate { return [[self alloc] initWithDelegate:delegate]; }
- (instancetype)init { return [self initWithDelegate:nil]; }

- (instancetype)initWithDelegate:(id)delegate {
    if ((self = [super init])) {
        _delegate = delegate;
        _inquiryLength = 10;
        _updateNewDeviceNames = YES;
        _searchType = kIOBluetoothDeviceSearchClassic;
        __weak IOBluetoothDeviceInquiry *weakSelf = self;
        _inquiry = BTInquiryCreate(^(NSString *event) { [weakSelf tellDelegate:event]; });
    }
    return self;
}

- (void)dealloc { BTInquiryStop(_inquiry); }

- (void)tellDelegate:(NSString *)event {
    id<IOBluetoothDeviceInquiryDelegate> delegate = _delegate;
    if ([event isEqual:@"started"]) {
        if ([delegate respondsToSelector:@selector(deviceInquiryStarted:)]) [delegate deviceInquiryStarted:self];
    } else if ([event isEqual:@"completed"] || [event isEqual:@"aborted"]) {
        if ([delegate respondsToSelector:@selector(deviceInquiryComplete:error:aborted:)]) {
            [delegate deviceInquiryComplete:self error:kIOReturnSuccess aborted:[event isEqual:@"aborted"]];
        }
    } else if ([delegate respondsToSelector:@selector(deviceInquiryDeviceFound:device:)]) {
        [delegate deviceInquiryDeviceFound:self device:[IOBluetoothDevice deviceWithKnownAddress:event]];
    }
}

- (id)delegate { return _delegate; }
- (void)setDelegate:(id)delegate { _delegate = delegate; }
- (uint8_t)inquiryLength { return _inquiryLength; }
- (void)setInquiryLength:(uint8_t)length { _inquiryLength = length; }
- (BOOL)updateNewDeviceNames { return _updateNewDeviceNames; }
- (void)setUpdateNewDeviceNames:(BOOL)updates { _updateNewDeviceNames = updates; }
// Only classic devices are searched for.
- (IOBluetoothDeviceSearchTypes)searchType { return _searchType; }
- (void)setSearchType:(IOBluetoothDeviceSearchTypes)type { _searchType = type; }

- (void)setSearchCriteria:(BluetoothServiceClassMajor)services
         majorDeviceClass:(BluetoothDeviceClassMajor)major
         minorDeviceClass:(BluetoothDeviceClassMinor)minor {
    BTInquirySetCriteria(_inquiry, services, major, minor);
}

- (IOReturn)start { return BTInquiryStart(_inquiry, _inquiryLength); }

- (IOReturn)stop {
    BTInquiryStop(_inquiry);
    return kIOReturnSuccess;
}

- (NSArray *)foundDevices {
    NSMutableArray *devices = [NSMutableArray array];
    for (NSString *address in BTInquiryFound(_inquiry)) [devices addObject:[IOBluetoothDevice deviceWithKnownAddress:address]];
    return devices;
}

- (void)clearFoundDevices { BTInquiryClear(_inquiry); }

@end
