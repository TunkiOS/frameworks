/*
 * A platform library for the tests: it implements just enough of the
 * platform contract (the core table's start, stop and event pump, and the
 * Bluetooth extension) to behave as a radio with one remote peripheral, and
 * exports hooks the tests use to look at what the framework asked and to
 * play the part of a remote central.
 */
#include <pthread.h>
#include <stdlib.h>
#include <string.h>
#include "TKP.h"
#include "TKPBluetooth.h"
#include <sys/socket.h>
#include <unistd.h>

#define MAX_EVENTS 128
#define DEVICE "AA:BB:CC:00:00:01"

enum Kind { kState, kDiscovered, kConnected, kDisconnected, kServices, kCharacteristics, kValue, kWritten, kSubscribe, kServerRead, kServerWrite, kGATTServices, kGATTIncluded, kGATTCharacteristics, kGATTDescriptors, kGATTValue, kGATTWritten, kGATTNotify, kGATTRSSI, kGATTPublished, kGATTUnpublished, kGATTServerRead, kGATTSubscription, kGATTServerNotify, kGATTCapacity, kMTU, kL2CAPPublished, kL2CAPUnpublished, kL2CAPOpened };

typedef struct Event {
    enum Kind kind;
    uint64_t request, instance;
    TKPStatus status;
    char a[48], b[48];
    uint8_t bytes[64];
    size_t length;
    int flag;
} Event;

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static Event queue[MAX_EVENTS];
static size_t head, tail;
static TKPBluetoothHandler handler;
static TKPBluetoothServerHandler server;
static TKPGATTClientHandler gattClient;
static TKPGATTServerHandler gattServer;
static TKPL2CAPHandler channelHandler;
static int mockChannelFD = -1;
static uint64_t publishedInstance, lastInstance;
static TKPBluetoothState radioState = kTKPBluetoothStatePoweredOn;
static bool scanning, advertising, notifyFull, notifying;
static char advertisedName[48], advertisedServices[128];
static int publishedServices, publishedCharacteristics;
static int notifyCount;
static uint8_t lastNotify[64];
static size_t lastNotifyLength;
static uint8_t lastServer[64];
static size_t lastServerLength;
static int lastServerResult = -100;
static uint8_t stored[64] = {1, 2, 3};
static size_t storedLength = 3;

static void push(Event event) {
    pthread_mutex_lock(&lock);
    queue[tail % MAX_EVENTS] = event;
    tail++;
    pthread_mutex_unlock(&lock);
}

static void copy(char *to, const char *from) { strncpy(to, from ? from : "", 47); to[47] = 0; }

static size_t pump(double timeout) {
    size_t count = 0;
    (void)timeout;
    for (;;) {
        Event e;
        pthread_mutex_lock(&lock);
        if (head == tail) { pthread_mutex_unlock(&lock); break; }
        e = queue[head % MAX_EVENTS];
        head++;
        pthread_mutex_unlock(&lock);
        count++;
        switch (e.kind) {
        case kGATTServices: case kGATTIncluded: case kGATTCharacteristics: case kGATTDescriptors: {
            TKPGATTAttributeInstance entries[2] = {{1, kTKPGATTServiceInstance, "180D", 0, true}, {2, kTKPGATTServiceInstance, "180D", 0, true}};
            size_t length = 2;
            if (e.kind == kGATTIncluded) { entries[0].identifier = 3; entries[0].primary = false; length = 1; }
            if (e.kind == kGATTCharacteristics) {
                entries[0] = (TKPGATTAttributeInstance){10, kTKPGATTCharacteristicInstance, "2A37", 0x12, false};
                entries[1] = (TKPGATTAttributeInstance){11, kTKPGATTCharacteristicInstance, "2A37", 0x1A, false};
            }
            if (e.kind == kGATTDescriptors) { entries[0] = (TKPGATTAttributeInstance){20, kTKPGATTDescriptorInstance, "2901", 0, false}; length = 1; }
            if (gattClient.discovered) gattClient.discovered(gattClient.context, e.request, e.a, e.instance, entries[0].kind, entries, length, (TKPGATTResult){kTKPStatusSuccess, NULL, 0});
            break;
        }
        case kGATTValue: if (gattClient.valueUpdated) gattClient.valueUpdated(gattClient.context, e.request, e.a, e.instance, e.bytes, e.length, (TKPGATTResult){0}); break;
        case kGATTWritten: if (gattClient.writeFinished) gattClient.writeFinished(gattClient.context, e.request, e.a, e.instance, (TKPGATTResult){0}); break;
        case kGATTRSSI: if (gattClient.rssiRead) gattClient.rssiRead(gattClient.context, e.request, e.a, -43, (TKPGATTResult){0}); break;
        case kGATTNotify: if (gattClient.notificationsChanged) gattClient.notificationsChanged(gattClient.context, e.request, e.a, e.instance, e.flag, (TKPGATTResult){0}); break;
        case kGATTPublished: if (gattServer.published) gattServer.published(gattServer.context, e.request, e.instance, (TKPGATTResult){0}); break;
        case kGATTUnpublished: if (gattServer.unpublished) gattServer.unpublished(gattServer.context, e.request, e.instance, (TKPGATTResult){0}); break;
        case kGATTServerRead: if (gattServer.read) gattServer.read(gattServer.context, "test-transaction", e.a, e.instance, 0, 20); break;
        case kGATTSubscription: if (gattServer.subscriptionChanged) gattServer.subscriptionChanged(gattServer.context, e.a, e.instance, 1); break;
        case kGATTServerNotify:
            if (gattServer.notificationFinished) gattServer.notificationFinished(gattServer.context, e.request, e.a, e.instance, (TKPGATTResult){0});
            if (gattServer.notificationCapacityChanged) gattServer.notificationCapacityChanged(gattServer.context);
            break;
        case kGATTCapacity: if (gattServer.notificationCapacityChanged) gattServer.notificationCapacityChanged(gattServer.context); break;
        case kMTU: if (handler.mtuChanged) handler.mtuChanged(handler.context, e.a, (uint16_t)e.flag); break;
        case kL2CAPPublished: if (channelHandler.published) channelHandler.published(channelHandler.context, e.request, (uint16_t)e.instance, e.status); break;
        case kL2CAPUnpublished: if (channelHandler.unpublished) channelHandler.unpublished(channelHandler.context, e.request, (uint16_t)e.instance, e.status); break;
        case kL2CAPOpened:
            if (channelHandler.opened) channelHandler.opened(channelHandler.context, e.request, e.a, (uint16_t)e.instance, e.flag, e.status);
            else if (e.flag >= 0) close(e.flag);
            break;
        case kState: if (handler.stateChanged) handler.stateChanged(handler.context, radioState); break;
        case kDiscovered: if (handler.deviceDiscovered) handler.deviceDiscovered(handler.context, e.a, e.b, -40, e.bytes, e.length); break;
        case kConnected: if (handler.connected) handler.connected(handler.context, e.request, e.a, e.status); break;
        case kDisconnected: if (handler.disconnected) handler.disconnected(handler.context, e.a, e.status); break;
        case kServices: {
            const char *list[] = {"180D"};
            if (handler.servicesDiscovered) handler.servicesDiscovered(handler.context, e.request, e.a, list, 1, e.status);
            break;
        }
        case kCharacteristics: {
            const char *list[] = {"2A37", "2A38"};
            const uint8_t props[] = {0x12, 0x0A};
            if (handler.characteristicsDiscovered) handler.characteristicsDiscovered(handler.context, e.request, e.a, e.b, list, props, 2, e.status);
            break;
        }
        case kValue: if (handler.valueUpdated) handler.valueUpdated(handler.context, e.request, e.a, e.b, e.bytes, e.length, e.status); break;
        case kWritten: if (handler.writeFinished) handler.writeFinished(handler.context, e.request, e.a, e.b, e.status); break;
        case kSubscribe: if (server.subscriptionChanged) server.subscriptionChanged(server.context, e.a, e.b, e.flag); break;
        case kServerRead:
            if (server.read) { lastServerResult = server.read(server.context, e.a, e.b, lastServer, sizeof lastServer); lastServerLength = lastServerResult > 0 ? (size_t)lastServerResult : 0; }
            break;
        case kServerWrite:
            if (server.write) lastServerResult = server.write(server.context, e.a, e.b, e.bytes, e.length) ? 1 : 0;
            break;
        }
    }
    return count;
}

static TKPStatus initialize(const TKPHost *host) { (void)host; return kTKPStatusSuccess; }
static void shutdown_platform(void) {}

static void setHandler(const TKPBluetoothHandler *h) { if (h) handler = *h; else memset(&handler, 0, sizeof handler); }
static TKPBluetoothState state(void) { return radioState; }

static TKPStatus startScan(const char *const *services, size_t count, bool duplicates) {
    (void)services; (void)count; (void)duplicates;
    Event e = {.kind = kDiscovered};
    copy(e.a, DEVICE);
    copy(e.b, "Mock Sensor");
    static const uint8_t advert[] = {
        12, 0x09, 'M', 'o', 'c', 'k', ' ', 'S', 'e', 'n', 's', 'o', 'r',
        3, 0x03, 0x0D, 0x18,
        2, 0x0A, 0xFC,
        4, 0xFF, 0x4C, 0x00, 0x01,
        5, 0x16, 0x0F, 0x18, 0x55, 0x66,
    };
    memcpy(e.bytes, advert, sizeof advert);
    e.length = sizeof advert;
    scanning = true;
    push(e);
    return kTKPStatusSuccess;
}
static void stopScan(void) { scanning = false; }

static TKPStatus connectDevice(uint64_t request, const char *device) {
    Event e = {.kind = kConnected, .request = request, .status = strcmp(device, DEVICE) == 0 ? kTKPStatusSuccess : kTKPStatusUnavailable};
    copy(e.a, device);
    push(e);
    return kTKPStatusSuccess;
}
static void disconnect(const char *device) { Event e = {.kind = kDisconnected, .status = kTKPStatusSuccess}; copy(e.a, device); push(e); }
static size_t maximumWriteLength(const char *device) { (void)device; return 100; }

static TKPStatus discoverServices(uint64_t request, const char *device) {
    Event e = {.kind = kServices, .request = request}; copy(e.a, device); push(e); return kTKPStatusSuccess;
}
static TKPStatus discoverCharacteristics(uint64_t request, const char *device, const char *service) {
    Event e = {.kind = kCharacteristics, .request = request}; copy(e.a, device); copy(e.b, service); push(e); return kTKPStatusSuccess;
}
static TKPStatus readValue(uint64_t request, const char *device, const char *characteristic) {
    Event e = {.kind = kValue, .request = request};
    copy(e.a, device); copy(e.b, characteristic);
    if (strcmp(characteristic, "2A38") == 0) { memcpy(e.bytes, stored, storedLength); e.length = storedLength; }
    else { e.bytes[0] = 0x06; e.bytes[1] = 0x40; e.length = 2; }
    push(e);
    return kTKPStatusSuccess;
}
static TKPStatus writeValue(uint64_t request, const char *device, const char *characteristic, const uint8_t *value, size_t length, bool withResponse) {
    if (length > sizeof stored) return kTKPStatusInvalid;
    memcpy(stored, value, length);
    storedLength = length;
    if (withResponse) {
        Event e = {.kind = kWritten, .request = request, .status = strcmp(characteristic, "2A38") == 0 ? kTKPStatusSuccess : kTKPStatusInvalid};
        copy(e.a, device); copy(e.b, characteristic); push(e);
    }
    return kTKPStatusSuccess;
}
static TKPStatus setNotifications(const char *device, const char *characteristic, bool enabled) {
    notifying = enabled;
    if (enabled) {
        Event e = {.kind = kValue, .request = 0, .length = 1}; e.bytes[0] = 0xAA; copy(e.a, device); copy(e.b, characteristic); push(e);
    }
    return kTKPStatusSuccess;
}

static void setServerHandler(const TKPBluetoothServerHandler *h) { if (h) server = *h; else memset(&server, 0, sizeof server); }
static TKPStatus publishServices(const TKPGATTService *services, size_t count) {
    publishedServices = (int)count;
    publishedCharacteristics = 0;
    for (size_t i = 0; i < count; i++) publishedCharacteristics += (int)services[i].count;
    return kTKPStatusSuccess;
}
static void unpublishServices(void) { publishedServices = 0; publishedCharacteristics = 0; }
static TKPStatus startAdvertising(const char *name, const char *const *services, size_t count) {
    copy(advertisedName, name);
    advertisedServices[0] = 0;
    for (size_t i = 0; i < count; i++) { if (i) strcat(advertisedServices, ","); strncat(advertisedServices, services[i], 20); }
    advertising = true;
    return kTKPStatusSuccess;
}
static void stopAdvertising(void) { advertising = false; }
static TKPStatus notifyValue(const char *characteristic, const uint8_t *value, size_t length) {
    (void)characteristic;
    if (notifyFull) return kTKPStatusNoMemory;
    notifyCount++;
    lastNotifyLength = length < sizeof lastNotify ? length : sizeof lastNotify;
    memcpy(lastNotify, value, lastNotifyLength);
    return kTKPStatusSuccess;
}

static void setGattClient(const TKPGATTClientHandler *value) { if (value) gattClient = *value; }
static void setGattServer(const TKPGATTServerHandler *value) { if (value) gattServer = *value; }
static TKPStatus gattEvent(enum Kind kind, uint64_t request, const char *device, uint64_t instance) {
    Event e = {.kind = kind, .request = request, .instance = instance}; copy(e.a, device); push(e); return kTKPStatusSuccess;
}
static TKPStatus discoverInstances(uint64_t request, const char *device, bool primary) {
    (void)primary; return gattEvent(kGATTServices, request, device, 0);
}
static TKPStatus discoverIncludes(uint64_t request, const char *device, uint64_t service) { return gattEvent(kGATTIncluded, request, device, service); }
static TKPStatus discoverChars(uint64_t request, const char *device, uint64_t service) { return gattEvent(kGATTCharacteristics, request, device, service); }
static TKPStatus discoverDescriptors(uint64_t request, const char *device, uint64_t characteristic) { return gattEvent(kGATTDescriptors, request, device, characteristic); }
static TKPStatus gattRead(uint64_t request, const char *device, uint64_t attribute, uint16_t offset) {
    (void)offset; Event e = {.kind = kGATTValue, .request = request, .instance = attribute, .length = 1};
    copy(e.a, device); e.bytes[0] = (uint8_t)attribute; lastInstance = attribute; push(e); return kTKPStatusSuccess;
}
static TKPStatus gattWrite(uint64_t request, const char *device, uint64_t attribute, uint16_t offset, const uint8_t *value, size_t length, bool response) {
    (void)offset; (void)value; (void)length; (void)response; lastInstance = attribute; return gattEvent(kGATTWritten, request, device, attribute);
}
static TKPStatus gattRSSI(uint64_t request, const char *device) { return gattEvent(kGATTRSSI, request, device, 0); }
static TKPStatus gattNotify(uint64_t request, const char *device, uint64_t attribute, bool enabled) {
    Event e = {.kind = kGATTNotify, .request = request, .instance = attribute, .flag = enabled}; copy(e.a, device); push(e); return kTKPStatusSuccess;
}
static TKPStatus publishInstance(uint64_t request, const TKPGATTLocalService *service) {
    publishedServices++; publishedCharacteristics += (int)service->characteristicCount;
    if (service->characteristicCount) publishedInstance = service->characteristics[0].attribute.identifier;
    return gattEvent(kGATTPublished, request, NULL, service->identifier);
}
static TKPStatus unpublishInstance(uint64_t request, uint64_t service) {
    publishedServices--; return gattEvent(kGATTUnpublished, request, NULL, service);
}
static TKPStatus respondInstance(const char *transaction, uint8_t status, const uint8_t *value, size_t length) {
    (void)transaction; lastServerResult = status; lastServerLength = length;
    if (length) memcpy(lastServer, value, length);
    return kTKPStatusSuccess;
}
static TKPStatus canNotifyInstance(const char *const *centrals, size_t count, uint64_t attribute, size_t length) {
    (void)centrals; (void)count; (void)attribute; (void)length;
    return notifyFull ? kTKPStatusNoMemory : kTKPStatusSuccess;
}
static TKPStatus notifyInstance(uint64_t request, const char *device, uint64_t attribute, const uint8_t *value, size_t length) {
    if (notifyFull) return kTKPStatusNoMemory;
    lastInstance = attribute; lastNotifyLength = length;
    if (length) memcpy(lastNotify, value, length);
    notifyCount++; return gattEvent(kGATTServerNotify, request, device, attribute);
}
static void setChannelHandler(const TKPL2CAPHandler *value) { if (value) channelHandler = *value; }
static TKPStatus publishChannel(uint64_t request, bool encrypted) {
    (void)encrypted;
    return gattEvent(kL2CAPPublished, request, NULL, 0x80);
}
static TKPStatus unpublishChannel(uint64_t request, uint16_t psm) {
    return gattEvent(kL2CAPUnpublished, request, NULL, psm);
}
static TKPStatus openChannel(uint64_t request, const char *device, uint16_t psm) {
    int fds[2];
    if (socketpair(AF_UNIX, SOCK_STREAM, 0, fds)) return kTKPStatusUnavailable;
    if (mockChannelFD >= 0) close(mockChannelFD);
    mockChannelFD = fds[0];
    Event e = {.kind = kL2CAPOpened, .request = request, .instance = psm, .flag = fds[1], .status = kTKPStatusSuccess};
    copy(e.a, device); push(e); return kTKPStatusSuccess;
}
static const TKPL2CAPInterface channelInterface = {
    .size = sizeof channelInterface, .setHandler = setChannelHandler,
    .publish = publishChannel, .unpublish = unpublishChannel, .open = openChannel,
};

static const TKPGATTClientInterface instanceClient = {
    .size = sizeof instanceClient, .setHandler = setGattClient, .discoverServices = discoverInstances,
    .discoverIncludedServices = discoverIncludes, .discoverCharacteristics = discoverChars,
    .discoverDescriptors = discoverDescriptors, .read = gattRead, .write = gattWrite, .setNotifications = gattNotify, .readRSSI = gattRSSI,
};
static const TKPGATTServerInterface instanceServer = {
    .size = sizeof instanceServer, .setHandler = setGattServer, .publish = publishInstance,
    .unpublish = unpublishInstance, .respond = respondInstance, .notify = notifyInstance, .canNotify = canNotifyInstance,
};

static TKPBluetoothInterface radio = {
    .size = sizeof(TKPBluetoothInterface), .version = kTKPBluetoothVersion,
    .setHandler = setHandler, .state = state, .startScan = startScan, .stopScan = stopScan,
    .connect = connectDevice, .disconnect = disconnect, .maximumWriteLength = maximumWriteLength,
    .discoverServices = discoverServices, .discoverCharacteristics = discoverCharacteristics,
    .read = readValue, .write = writeValue, .setNotifications = setNotifications,
    .setServerHandler = setServerHandler, .publishServices = publishServices, .unpublishServices = unpublishServices,
    .startAdvertising = startAdvertising, .stopAdvertising = stopAdvertising, .notify = notifyValue,
};

static const void *extension(const char *name, uint32_t version) {
    (void)version;
    return strcmp(name, kTKPBluetoothExtension) == 0 ? &radio : NULL;
}

static TKPInterface core = {
    .size = sizeof(TKPInterface), .version = kTKPVersion, .name = "mock", .implementationVersion = "1",
    .initialize = initialize, .shutdown = shutdown_platform, .pumpEvents = pump, .extension = extension,
};

__attribute__((visibility("default"))) const TKPInterface *TKPGetInterface(uint32_t version) { (void)version; return &core; }

/* Hooks for the tests. */
#define HOOK __attribute__((visibility("default")))
HOOK void MockReset(void) {
    pthread_mutex_lock(&lock); head = tail = 0; pthread_mutex_unlock(&lock);
    scanning = advertising = notifyFull = notifying = false;
    publishedServices = publishedCharacteristics = notifyCount = 0;
    lastNotifyLength = lastServerLength = 0; lastServerResult = -100;
    radioState = kTKPBluetoothStatePoweredOn;
    advertisedName[0] = advertisedServices[0] = 0;
}
HOOK int MockPublishedServiceCount(void) { return publishedServices; }
HOOK int MockPublishedCharacteristicCount(void) { return publishedCharacteristics; }
HOOK int MockIsAdvertising(void) { return advertising; }
HOOK const char *MockAdvertisedName(void) { return advertisedName; }
HOOK const char *MockAdvertisedServices(void) { return advertisedServices; }
HOOK int MockIsScanning(void) { return scanning; }
HOOK int MockIsNotifying(void) { return notifying; }
HOOK void MockSetNotifyFull(int full) {
    bool wasFull = notifyFull;
    notifyFull = full;
    if (wasFull && !full) push((Event){.kind = kGATTCapacity});
}
HOOK int MockNotifyCount(void) { return notifyCount; }
HOOK size_t MockLastNotify(uint8_t *out, size_t capacity) { size_t n = lastNotifyLength < capacity ? lastNotifyLength : capacity; memcpy(out, lastNotify, n); return n; }
HOOK void MockSetState(int value) { radioState = (TKPBluetoothState)value; Event e = {.kind = kState}; push(e); }
HOOK void MockCentralSubscribe(const char *central, const char *characteristic, int on) {
    Event e = {.kind = kSubscribe, .flag = on}; copy(e.a, central); copy(e.b, characteristic); push(e);
}
HOOK void MockCentralRead(const char *central, const char *characteristic) {
    Event e = {.kind = kServerRead}; copy(e.a, central); copy(e.b, characteristic); lastServerResult = -100; push(e);
}
HOOK void MockCentralWrite(const char *central, const char *characteristic, const uint8_t *bytes, size_t length) {
    Event e = {.kind = kServerWrite, .length = length}; copy(e.a, central); copy(e.b, characteristic); memcpy(e.bytes, bytes, length); lastServerResult = -100; push(e);
}
HOOK int MockLastServerResult(void) { return lastServerResult; }
HOOK size_t MockLastServerBytes(uint8_t *out, size_t capacity) { size_t n = lastServerLength < capacity ? lastServerLength : capacity; memcpy(out, lastServer, n); return n; }
HOOK void MockDropPeripheral(void) { Event e = {.kind = kDisconnected, .status = kTKPStatusUnavailable}; copy(e.a, DEVICE); push(e); }


HOOK void MockEnableGattInstances(void) {
    radio.version = kTKPBluetoothVersion;
    radio.gattClient = &instanceClient;
    radio.gattServer = &instanceServer;
    radio.l2cap = &channelInterface;
}
HOOK uint64_t MockLastInstance(void) { return lastInstance; }
HOOK void MockInstanceRead(void) { lastServerResult = -100; gattEvent(kGATTServerRead, 0, DEVICE, publishedInstance); }
HOOK void MockInstanceSubscribe(void) { gattEvent(kGATTSubscription, 0, DEVICE, publishedInstance); }
HOOK void MockInstanceMTU(uint16_t mtu) {
    Event e = {.kind = kMTU, .flag = mtu}; copy(e.a, DEVICE); push(e);
}

HOOK int MockChannelSend(const uint8_t *data, size_t length) {
    return mockChannelFD >= 0 ? (int)write(mockChannelFD, data, length) : -1;
}
HOOK int MockChannelRead(uint8_t *data, size_t length) {
    return mockChannelFD >= 0 ? (int)recv(mockChannelFD, data, length, MSG_DONTWAIT) : -1;
}
HOOK void MockIncomingChannel(void) { (void)openChannel(0, DEVICE, 0x80); }
