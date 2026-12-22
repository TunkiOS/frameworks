#import <Foundation/Foundation.h>
#import <IOBluetooth/IOBluetooth.h>

// The functions of Bridge.swift, and what the classes give each other. Addresses are strings such as
// "00-1b-ab-03-04-ff", and identifiers of services are their bytes.

#define HIDDEN __attribute__((visibility("hidden")))

/// An address as it is written here, from any way to write it, or nil.
extern HIDDEN NSString *BTAddress(NSString *text);
extern HIDDEN NSString *BTAddressText(const uint8_t *bytes, NSString *separator);
extern HIDDEN BOOL BTAddressBytes(NSString *text, uint8_t *bytes);

/// The controller, as a dictionary of address, name, class and powered, or nil without one.
extern HIDDEN NSDictionary *BTController(void);
extern HIDDEN IOReturn BTSetPowered(BOOL isPowered);
/// What is known of a device: name, class, paired, connected, favorite, signal and services, or nil.
extern HIDDEN NSDictionary *BTDevice(NSString *address);
/// The addresses of the devices that are paired, or that are favorites.
extern HIDDEN NSArray *BTDevices(BOOL favorites);
extern HIDDEN IOReturn BTSetConnected(BOOL isConnected, NSString *address);

/// A search, which calls back on the main queue with "started", an address, "completed" or "aborted".
extern HIDDEN id BTInquiryCreate(void (^tell)(NSString *event)) NS_RETURNS_RETAINED;
extern HIDDEN IOReturn BTInquiryStart(id inquiry, uint8_t length);
extern HIDDEN void BTInquiryStop(id inquiry);
extern HIDDEN NSArray *BTInquiryFound(id inquiry);
extern HIDDEN void BTInquiryClear(id inquiry);
extern HIDDEN void BTInquirySetCriteria(id inquiry, uint32_t services, uint32_t major, uint32_t minor);

/// An identifier's bytes in more bytes, or nil.
extern HIDDEN NSData *BTWidenedUUID(NSData *uuid, NSInteger length);
extern HIDDEN BOOL BTSameUUID(NSData *one, NSData *other);

/// An element's model. The value is a number, a string, an identifier's data, or an array of models.
extern HIDDEN id BTElementCreate(uint8_t kind, uint8_t sizeDescriptor, id value) NS_RETURNS_RETAINED;
extern HIDDEN NSString *BTElementDescription(id element);
extern HIDDEN BOOL BTElementContains(id element, id other);
extern HIDDEN BOOL BTElementIsEqual(id element, id other);
/// The descriptor for a size, or -1.
extern HIDDEN NSInteger BTSizeDescriptor(uint8_t kind, NSInteger size);
extern HIDDEN NSInteger BTEncodedLength(NSInteger size, uint8_t sizeDescriptor);

/// A record's model, of elements' models by their numbers.
extern HIDDEN id BTRecordCreate(NSDictionary *elements) NS_RETURNS_RETAINED;
extern HIDDEN NSString *BTRecordName(id record);
extern HIDDEN BOOL BTRecordHandle(id record, uint64_t *handle);
extern HIDDEN BOOL BTRecordParameter(id record, uint16_t protocol, uint64_t *parameter);
extern HIDDEN uint64_t BTRecordHandsFreeFeatures(id record);
extern HIDDEN BOOL BTRecordContainsAll(id record, NSArray *uuids);

extern HIDDEN BOOL BTIsPersonalInformation(NSString *name);
extern HIDDEN NSString *BTUniqueName(NSString *name, NSString *folder);

@interface IOBluetoothSDPDataElement (Model)
- (id)model;
@end

@interface IOBluetoothDevice (Addresses)
/// The one object for the device of an address.
+ (instancetype)deviceWithKnownAddress:(NSString *)address;
@end
