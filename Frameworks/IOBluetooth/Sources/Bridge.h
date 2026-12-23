#import <Foundation/Foundation.h>
#import <IOBluetooth/IOBluetooth.h>

// The functions of Bridge.swift, and what the classes give each other. Addresses are strings such as
// "00-1b-ab-03-04-ff", and identifiers of services are their bytes.

#define HIDDEN __attribute__((visibility("hidden")))

/// Does something on the main run loop, in the order this is called, also while that runs inside something else.
extern HIDDEN void BTOnMain(void (^body)(void));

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
/// Pairs with a device that is connected, if it needs nothing of the user.
extern HIDDEN IOReturn BTAuthenticate(NSString *address);

extern HIDDEN BOOL BTListen(BOOL isRFCOMM, uint16_t number);
extern HIDDEN void BTStopListening(BOOL isRFCOMM, uint16_t number);

/// A channel, which tells on the main run loop of "opened", "data" and "closed".
typedef void (^BTChannelTell)(NSString *event, NSData *data, IOReturn status);
extern HIDDEN id BTChannelCreate(NSString *address, BOOL isRFCOMM, uint16_t number, BTChannelTell tell) NS_RETURNS_RETAINED;
/// One that a device opened. It is closed if the result is let go of.
extern HIDDEN id BTChannelCreateIncoming(id link, BTChannelTell tell) NS_RETURNS_RETAINED;
/// A link's address, whether it is rfcomm, and number.
extern HIDDEN NSDictionary *BTLinkDescription(id link);
extern HIDDEN IOReturn BTChannelOpen(id channel, BOOL waits);
extern HIDDEN void BTChannelAccept(id channel);
/// Sends bytes. Without a block to call when that is done, it waits.
extern HIDDEN IOReturn BTChannelWrite(id channel, const void *bytes, NSInteger length, void (^done)(IOReturn status));
/// Says that the program was given bytes.
extern HIDDEN void BTChannelTake(id channel, NSInteger length);
extern HIDDEN IOReturn BTChannelClose(id channel);
extern HIDDEN BOOL BTChannelIsOpen(id channel);
extern HIDDEN uint16_t BTChannelMTU(id channel, BOOL isIncoming);

/// A pairing, which tells on the main run loop of "started", "connecting", "connected", "code", "confirmation" and "typing"
/// with a number, and "finished" with 1 if numbers were used.
extern HIDDEN id BTPairingCreate(NSString *address, void (^tell)(NSString *event, uint32_t number, IOReturn status)) NS_RETURNS_RETAINED;
extern HIDDEN IOReturn BTPairingStart(id pairing);
extern HIDDEN void BTPairingStop(id pairing);
extern HIDDEN void BTPairingReplyCode(id pairing, const uint8_t *bytes, NSInteger length);
extern HIDDEN void BTPairingReplyIsSame(id pairing, BOOL isSame);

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
/// An element's kind, descriptor, size, and value as above, if it has one.
extern HIDDEN NSDictionary *BTElementParts(id element);
extern HIDDEN NSString *BTElementDescription(id element);
extern HIDDEN BOOL BTElementContains(id element, id other);
extern HIDDEN BOOL BTElementIsEqual(id element, id other);
/// The descriptor for a size, or -1.
extern HIDDEN NSInteger BTSizeDescriptor(uint8_t kind, NSInteger size);
extern HIDDEN NSInteger BTEncodedLength(NSInteger size, uint8_t sizeDescriptor);

/// A record's model, of elements' models by their numbers.
extern HIDDEN id BTRecordCreate(NSDictionary *elements) NS_RETURNS_RETAINED;
extern HIDDEN NSDictionary<NSNumber *, id> *BTRecordElements(id record);
/// The number that a service dictionary's key begins with, or -1.
extern HIDDEN int32_t BTAttributeNumber(NSString *key);
/// Asks a device for its records of some services, or for all, and calls back on the main run loop.
extern HIDDEN void BTFindRecords(NSString *address, NSArray *uuids, void (^done)(IOReturn status, NSArray *records));
/// Announces a record, or gives nil.
extern HIDDEN id BTPublish(id record) NS_RETURNS_RETAINED;
extern HIDDEN id BTPublishedRecord(id publication);
extern HIDDEN IOReturn BTUnpublish(id publication);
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

@interface IOBluetoothSDPServiceRecord (Model)
/// The record of a device's that a model describes.
+ (instancetype)recordWithModel:(id)model device:(IOBluetoothDevice *)device;
@end

/// What can be registered for.
typedef NS_ENUM(NSInteger, BTOccasion) { BTOccasionConnect, BTOccasionDisconnect, BTOccasionChannelOpen, BTOccasionChannelClose };

@interface IOBluetoothUserNotification (Registering)
/// Has a method called with the notification and an object each time something happens to one of the objects that match,
/// until it is unregistered. The observer isn't kept.
+ (instancetype)notificationFor:(BTOccasion)occasion observer:(id)observer selector:(SEL)selector matching:(BOOL (^)(id object))matches;
/// Has a block called.
+ (instancetype)notificationFor:(BTOccasion)occasion calling:(void (^)(IOBluetoothUserNotification *notification, id object))block
                       matching:(BOOL (^)(id object))matches;
/// Listens for a number's channels for as long as this is registered.
- (void)listenForRFCOMM:(BOOL)isRFCOMM number:(uint16_t)number;
/// Calls everything that is registered for something, and says whether there was any.
+ (BOOL)tellOf:(BTOccasion)occasion object:(id)object;
/// What happens unasked, on the main run loop: "on" and "off", "connected" and "disconnected" with an address, and "channel"
/// with a link.
+ (void)receive:(NSString *)event object:(id)object;
@end

@interface IOBluetoothRFCOMMChannel (Opening)
/// A channel that isn't open yet.
+ (instancetype)channelToDevice:(IOBluetoothDevice *)device number:(BluetoothRFCOMMChannelID)number delegate:(id)delegate;
/// The open channel with a number to a device.
+ (instancetype)openChannelToDevice:(IOBluetoothDevice *)device number:(BluetoothRFCOMMChannelID)number;
+ (void)receiveLink:(id)link device:(IOBluetoothDevice *)device number:(BluetoothRFCOMMChannelID)number;
- (IOReturn)openAndWait:(BOOL)waits;
@end

@interface IOBluetoothL2CAPChannel (Opening)
+ (instancetype)channelToDevice:(IOBluetoothDevice *)device number:(BluetoothL2CAPPSM)number delegate:(id)delegate;
+ (instancetype)openChannelToDevice:(IOBluetoothDevice *)device number:(BluetoothL2CAPPSM)number;
+ (void)receiveLink:(id)link device:(IOBluetoothDevice *)device number:(BluetoothL2CAPPSM)number;
- (IOReturn)openAndWait:(BOOL)waits;
@end
