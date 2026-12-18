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

#define MAX_EVENTS 128
#define DEVICE "AA:BB:CC:00:00:01"

enum Kind { kState, kDiscovered, kConnected, kDisconnected, kServices, kCharacteristics, kValue, kWritten, kSubscribe, kServerRead, kServerWrite };

typedef struct Event {
    enum Kind kind;
    uint64_t request;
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

static TKPStatus connect(uint64_t request, const char *device) {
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

static TKPBluetoothInterface radio = {
    .size = sizeof(TKPBluetoothInterface), .version = kTKPBluetoothVersion,
    .setHandler = setHandler, .state = state, .startScan = startScan, .stopScan = stopScan,
    .connect = connect, .disconnect = disconnect, .maximumWriteLength = maximumWriteLength,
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
HOOK void MockSetNotifyFull(int full) { notifyFull = full; }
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
