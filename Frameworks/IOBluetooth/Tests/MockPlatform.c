/*
 * A platform library for the tests, whose classic Bluetooth the test scripts. A device at 11:22:33:44:55:66 is there, and what
 * it does happens in pumpEvents, as the contract says. MOCK_BLUETOOTH says what the library is without: "old" has a table
 * from before there was a classic one, "none" has a null one, and "hidden" has no controller.
 */
#include <pthread.h>
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include "TKP.h"
#include "TKPBluetooth.h"

#define PEER "11:22:33:44:55:66"

static const TKPBluetoothClassicHandler *handler;
static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static bool powered = true, wasPowered = true, connected, wasConnected, paired, searching, found;
static char asked[4096];
static int peer = -1;

/* What is to be done in the next pumpEvents. */
typedef struct { int kind; uint64_t request; int protocol; uint16_t number; TKPStatus status; } Work;
enum { Connect = 1, Pair, Ask, Records, Publish, Listen, Open };
static Work works[64];
static int count;

static void note(const char *what, const char *detail, int number) {
    char line[256];
    snprintf(line, sizeof line, "%s %s %d;", what, detail ? detail : "-", number);
    strlcat(asked, line, sizeof asked);
}
static TKPStatus add(Work work) {
    pthread_mutex_lock(&lock);
    works[count++] = work;
    pthread_mutex_unlock(&lock);
    return kTKPStatusSuccess;
}

/* What the test does. */
const char *mockAsked(void) {
    static char last[sizeof asked];
    pthread_mutex_lock(&lock);
    strcpy(last, asked);
    asked[0] = 0;
    pthread_mutex_unlock(&lock);
    return last;
}
void mockSetPowered(bool isOn) { powered = isOn; }
void mockSetConnected(bool isConnected) { connected = isConnected; }
/* The device wants to pair, in one of the contract's ways. */
void mockAsk(int kind, int passkey) { add((Work){Ask, .number = kind, .request = passkey}); }
/* The pairing ends. */
static uint64_t pairing;
void mockEndPairing(int status) {
    paired = status == 0;
    add((Work){Pair, pairing, .status = status});
}
/* The device opens a channel. */
void mockOpen(int protocol, int number) { add((Work){Open, 0, protocol, number}); }
/* The device's end of the channel that opened last. */
int mockPeer(void) { return peer; }

/* The device. */
static const char *services[] = {"00001101-0000-1000-8000-00805f9b34fb"};
static TKPBluetoothDevice device(void) {
    return (TKPBluetoothDevice){.size = sizeof(TKPBluetoothDevice), .address = PEER, .name = "Mock", .deviceClass = 0x240404, .rssi = -40,
                                .rssiKnown = found, .paired = paired, .connected = connected, .services = services, .serviceCount = 1};
}

static void setHandler(const TKPBluetoothClassicHandler *given) { handler = given; }
static TKPStatus controller(void (*visit)(void *, const TKPBluetoothController *), void *context) {
    const char *mode = getenv("MOCK_BLUETOOTH");
    if (mode && strcmp(mode, "hidden") == 0) return kTKPStatusUnavailable;
    visit(context, &(TKPBluetoothController){sizeof(TKPBluetoothController), "AA:BB:CC:DD:EE:FF", "Computer", 0x10C, powered, false});
    return kTKPStatusSuccess;
}
static TKPStatus setPowered(bool isOn) { powered = isOn; return kTKPStatusSuccess; }
static TKPStatus devices(void (*visit)(void *, const TKPBluetoothDevice *), void *context) {
    TKPBluetoothDevice one = device();
    if (paired || connected) visit(context, &one);
    return kTKPStatusSuccess;
}
static TKPStatus startInquiry(void) { searching = true; return kTKPStatusSuccess; }
static void stopInquiry(void) { searching = found = false; }
static TKPStatus connectDevice(uint64_t request, const char *address) {
    note("connect", address, 0);
    return add((Work){Connect, request, .status = strcmp(address, PEER) ? kTKPStatusUnavailable : kTKPStatusSuccess});
}
static TKPStatus disconnectDevice(const char *address) { note("disconnect", address, 0); connected = false; return kTKPStatusSuccess; }
static TKPStatus pairDevice(uint64_t request, const char *address) { note("pair", address, 0); pairing = request; return kTKPStatusSuccess; }
static TKPStatus cancelPairing(const char *address) { note("cancel", address, 0); return add((Work){Pair, pairing, .status = kTKPStatusCanceled}); }
static TKPStatus replyPairing(uint64_t request, bool accepted, const char *pin, uint32_t passkey) {
    note(accepted ? "accept" : "refuse", pin, passkey);
    return kTKPStatusSuccess;
}
static TKPStatus findRecords(uint64_t request, const char *address, const char *service) {
    note("find", service, 0);
    return add((Work){Records, request, .number = service != NULL});
}
static TKPStatus publishRecord(uint64_t request, const TKPBluetoothServiceRecord *record) {
    note("publish", NULL, (int)record->length);
    return add((Work){Publish, request});
}
static TKPStatus unpublishRecord(uint64_t record) { note("unpublish", NULL, (int)record); return kTKPStatusSuccess; }
static TKPStatus openChannel(uint64_t request, const char *address, TKPBluetoothProtocol protocol, uint16_t number, const char *service, bool encrypted) {
    note("open", address, number);
    /* The device has nothing on 13. */
    return add((Work){Open, request, protocol, number, number == 13 ? kTKPStatusUnavailable : kTKPStatusSuccess});
}
static TKPStatus listenOn(uint64_t request, TKPBluetoothProtocol protocol, uint16_t number, bool encrypted) {
    note("listen", protocol == kTKPBluetoothProtocolRFCOMM ? "rfcomm" : "l2cap", number);
    /* Another program has 5. */
    return add((Work){Listen, request, protocol, number ? number : 21, number == 5 ? kTKPStatusUnavailable : kTKPStatusSuccess});
}
static TKPStatus stopListening(TKPBluetoothProtocol protocol, uint16_t number) { note("stop", NULL, number); return kTKPStatusSuccess; }

static const TKPBluetoothClassicInterface classic = {
    .size = sizeof classic, .setHandler = setHandler, .controller = controller, .setPowered = setPowered, .devices = devices,
    .startInquiry = startInquiry, .stopInquiry = stopInquiry, .connect = connectDevice, .disconnect = disconnectDevice, .pair = pairDevice,
    .cancelPairing = cancelPairing, .replyPairing = replyPairing, .findRecords = findRecords, .publishRecord = publishRecord,
    .unpublishRecord = unpublishRecord, .openChannel = openChannel, .listen = listenOn, .stopListening = stopListening};

static void openNow(Work work) {
    TKPBluetoothChannel channel = {sizeof channel, work.request, PEER, work.protocol, work.number, 200, 100, -1, work.status};
    if (work.status == kTKPStatusSuccess) {
        int pair[2];
        if (socketpair(AF_UNIX, work.protocol == kTKPBluetoothProtocolRFCOMM ? SOCK_STREAM : SOCK_DGRAM, 0, pair)) abort();
        channel.fd = pair[0];
        peer = pair[1];
        connected = true;
    }
    handler->channelOpened(handler->context, &channel);
}

static void perform(Work work) {
    /* {0: 0x10005, 1: {1101}, 4: {{L2CAP}, {RFCOMM, 7}}, 0x100: "Serial"} and {0: 0x10006, 1: {110B}}. */
    static const uint8_t serial[] = {0x35, 44, 9, 0, 0, 10, 0, 1, 0, 5, 9, 0, 1, 0x35, 3, 0x19, 0x11, 1, 9, 0, 4, 0x35, 12, 0x35, 3, 0x19, 1, 0,
                                     0x35, 5, 0x19, 0, 3, 8, 7, 9, 1, 0, 0x25, 6, 'S', 'e', 'r', 'i', 'a', 'l'};
    static const uint8_t audio[] = {0x35, 16, 9, 0, 0, 10, 0, 1, 0, 6, 9, 0, 1, 0x35, 3, 0x19, 0x11, 0x0B};
    TKPBluetoothServiceRecord records[] = {{serial, sizeof serial}, {audio, sizeof audio}};
    void *context = handler->context;
    switch (work.kind) {
    case Connect:
        if (work.status == kTKPStatusSuccess) connected = true;
        handler->connected(context, work.request, PEER, work.status);
        break;
    case Pair: handler->paired(context, work.request, PEER, work.status); break;
    case Ask: handler->pairingRequested(context, 70 + work.number, PEER, work.number, (uint32_t)work.request, NULL); break;
    case Records: handler->recordsFound(context, work.request, PEER, records, work.number ? 1 : 2, kTKPStatusSuccess); break;
    case Publish: handler->recordPublished(context, work.request, 33, kTKPStatusSuccess); break;
    case Listen: handler->listening(context, work.request, work.protocol, work.number, work.status); break;
    case Open: openNow(work); break;
    }
}

static TKPStatus initialize(const TKPHost *host) { return kTKPStatusSuccess; }
static size_t pumpEvents(double timeout) {
    Work now[64];
    pthread_mutex_lock(&lock);
    int number = count;
    memcpy(now, works, sizeof now);
    count = 0;
    pthread_mutex_unlock(&lock);
    if (!handler) return 0;
    TKPBluetoothDevice one = device();
    if (searching && !found) {
        found = one.rssiKnown = true;
        handler->deviceFound(handler->context, &one);
    }
    for (int index = 0; index < number; index++) perform(now[index]);
    if (powered != wasPowered) {
        wasPowered = powered;
        handler->controllerChanged(handler->context);
    }
    if (connected != wasConnected) {
        wasConnected = connected;
        one = device();
        handler->deviceChanged(handler->context, &one);
    }
    return number;
}

static const void *extension(const char *name, uint32_t version) {
    static TKPBluetoothInterface table = {.size = sizeof table, .version = kTKPBluetoothVersion, .classic = &classic};
    const char *mode = getenv("MOCK_BLUETOOTH");
    if (mode && strcmp(mode, "none") == 0) table.classic = NULL;
    /* What is after the table's size is not to be read. */
    if (mode && strcmp(mode, "old") == 0) table.size = offsetof(TKPBluetoothInterface, classic);
    return strcmp(name, kTKPBluetoothExtension) == 0 ? &table : NULL;
}

const TKPInterface *TKPGetInterface(uint32_t version) {
    static TKPInterface table = {
        .size = sizeof table, .version = kTKPVersion, .name = "mock", .initialize = initialize, .pumpEvents = pumpEvents, .extension = extension};
    return &table;
}
