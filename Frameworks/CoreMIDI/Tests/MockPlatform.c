/*
 * A platform library for the tests: it implements just enough of the
 * platform contract (the core table's start, stop and event pump, and the
 * MIDI extension) to behave as a machine with one keyboard attached, and
 * exports hooks the tests use to look at what the framework asked and to
 * change the surroundings. With MOCK_NO_MIDI set in the environment it
 * offers no MIDI extension.
 */
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "TKP.h"
#include "TKPMIDI.h"

#define MAX_EVENTS 64
#define MAX_ENDPOINTS 32
#define MAX_BYTES 1024

typedef struct Endpoint {
    bool used;
    int32_t id;
    TKPMIDIDirection direction;
    char name[64], device[64];
    bool hasDevice, isVirtual;
} Endpoint;

typedef struct Event {
    bool changed;
    int32_t endpoint;
    double timestamp;
    uint8_t bytes[MAX_BYTES];
    size_t length;
} Event;

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static Endpoint endpoints[MAX_ENDPOINTS];
static Event queue[MAX_EVENTS];
static size_t head, tail;
static TKPMIDIHandler handler;
static int32_t nextVirtual = 100;
static int connected[MAX_ENDPOINTS];

static int32_t lastSendDestination;
static double lastSendTime;
static uint8_t lastSendBytes[MAX_BYTES];
static size_t lastSendLength;
static int sendCount;
static int32_t lastEmitSource;
static uint8_t lastEmitBytes[MAX_BYTES];
static size_t lastEmitLength;
static int emitCount;

static double now(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (double)t.tv_sec + (double)t.tv_nsec * 1e-9;
}

static Endpoint *find(int32_t id) {
    for (int i = 0; i < MAX_ENDPOINTS; i++) if (endpoints[i].used && endpoints[i].id == id) return &endpoints[i];
    return NULL;
}

static Endpoint *add(int32_t id, TKPMIDIDirection direction, const char *name, const char *device, bool isVirtual) {
    for (int i = 0; i < MAX_ENDPOINTS; i++) {
        if (endpoints[i].used) continue;
        endpoints[i] = (Endpoint){.used = true, .id = id, .direction = direction, .isVirtual = isVirtual};
        connected[i] = 0;
        strncpy(endpoints[i].name, name, 63);
        if (device) { strncpy(endpoints[i].device, device, 63); endpoints[i].hasDevice = true; }
        return &endpoints[i];
    }
    return NULL;
}

static void push(Event e) {
    pthread_mutex_lock(&lock);
    queue[tail % MAX_EVENTS] = e;
    tail++;
    pthread_mutex_unlock(&lock);
}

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
        if (e.changed) { if (handler.endpointsChanged) handler.endpointsChanged(handler.context); }
        else if (handler.received) handler.received(handler.context, e.endpoint, e.timestamp, e.bytes, e.length);
    }
    return count;
}

static void reset_world(void);
static TKPStatus initialize(const TKPHost *host) { (void)host; reset_world(); return kTKPStatusSuccess; }
static void shutdown_platform(void) {}
static double monotonic(void) { return now(); }

static void setHandler(const TKPMIDIHandler *h) { handler = *h; }

static void enumerate(void (*visit)(void *, const TKPMIDIEndpointInfo *), void *context) {
    Endpoint copy[MAX_ENDPOINTS];
    pthread_mutex_lock(&lock);
    memcpy(copy, endpoints, sizeof copy);
    pthread_mutex_unlock(&lock);
    for (int i = 0; i < MAX_ENDPOINTS; i++) {
        if (!copy[i].used) continue;
        TKPMIDIEndpointInfo info = {.size = sizeof info, .endpoint = copy[i].id, .direction = copy[i].direction, .name = copy[i].name,
                                    .device = copy[i].hasDevice ? copy[i].device : NULL, .virtualEndpoint = copy[i].isVirtual};
        if (copy[i].hasDevice) { info.manufacturer = "Acme"; info.model = "K1"; }
        visit(context, &info);
    }
}

static TKPStatus connect_source(int32_t source) {
    Endpoint *e = find(source);
    if (!e || e->direction != kTKPMIDISource) return kTKPStatusInvalid;
    connected[e - endpoints]++;
    return kTKPStatusSuccess;
}
static void disconnect_source(int32_t source) {
    Endpoint *e = find(source);
    if (e && connected[e - endpoints] > 0) connected[e - endpoints]--;
}
static TKPStatus send_data(int32_t destination, double timestamp, const uint8_t *data, size_t length) {
    Endpoint *e = find(destination);
    if (!e || e->direction != kTKPMIDIDestination || length > MAX_BYTES) return kTKPStatusInvalid;
    lastSendDestination = destination;
    lastSendTime = timestamp;
    memcpy(lastSendBytes, data, length);
    lastSendLength = length;
    sendCount++;
    return kTKPStatusSuccess;
}
static TKPStatus virtual_create(const char *name, TKPMIDIDirection direction, int32_t *endpoint) {
    int32_t id = nextVirtual++;
    if (!add(id, direction, name, NULL, true)) return kTKPStatusNoMemory;
    *endpoint = id;
    return kTKPStatusSuccess;
}
static void virtual_destroy(int32_t endpoint) {
    Endpoint *e = find(endpoint);
    if (e) e->used = false;
}
static TKPStatus emit_data(int32_t source, double timestamp, const uint8_t *data, size_t length) {
    Endpoint *e = find(source);
    (void)timestamp;
    if (!e || e->direction != kTKPMIDISource || length > MAX_BYTES) return kTKPStatusInvalid;
    lastEmitSource = source;
    memcpy(lastEmitBytes, data, length);
    lastEmitLength = length;
    emitCount++;
    return kTKPStatusSuccess;
}

static TKPMIDIInterface midi = {
    .size = sizeof(TKPMIDIInterface), .version = kTKPMIDIVersion, .setHandler = setHandler, .enumerate = enumerate,
    .connect = connect_source, .disconnect = disconnect_source, .send = send_data, .virtualCreate = virtual_create,
    .virtualDestroy = virtual_destroy, .emit = emit_data,
};

static const void *extension(const char *name, uint32_t version) {
    (void)version;
    if (strcmp(name, kTKPMIDIExtension) == 0) return getenv("MOCK_NO_MIDI") ? NULL : &midi;
    return NULL;
}

static void release(void *pointer) { free(pointer); }

static TKPInterface core = {
    .size = sizeof(TKPInterface), .version = kTKPVersion, .name = "mock", .implementationVersion = "1",
    .initialize = initialize, .shutdown = shutdown_platform, .pumpEvents = pump, .extension = extension, .free = release,
    .monotonicTime = monotonic,
};

__attribute__((visibility("default"))) const TKPInterface *TKPGetInterface(uint32_t version) { (void)version; return &core; }

/* Hooks for the tests. */
#define HOOK __attribute__((visibility("default")))

/* Puts the machine back to one keyboard (one source and one destination, on one device) and one program's virtual source. */
static void reset_world(void) {
    pthread_mutex_lock(&lock);
    memset(endpoints, 0, sizeof endpoints);
    memset(connected, 0, sizeof connected);
    head = tail = 0;
    nextVirtual = 100;
    sendCount = emitCount = 0;
    lastSendLength = lastEmitLength = 0;
    add(1, kTKPMIDISource, "Port 1", "Mock Keyboard", false);
    add(-1, kTKPMIDIDestination, "Port 1", "Mock Keyboard", false);
    add(2, kTKPMIDISource, "Other Program Out", NULL, true);
    pthread_mutex_unlock(&lock);
}
HOOK void MockReset(void) {
    reset_world();
    push((Event){.changed = true});
}
HOOK void MockAddEndpoint(int32_t id, int isSource, const char *name, const char *device) {
    pthread_mutex_lock(&lock);
    add(id, isSource ? kTKPMIDISource : kTKPMIDIDestination, name, device, device == NULL);
    pthread_mutex_unlock(&lock);
    push((Event){.changed = true});
}
HOOK void MockRemoveEndpoint(int32_t id) {
    pthread_mutex_lock(&lock);
    Endpoint *e = find(id);
    if (e) e->used = false;
    pthread_mutex_unlock(&lock);
    push((Event){.changed = true});
}
/* Has data arrive on an endpoint, as if the hardware sent it. */
HOOK void MockInject(int32_t endpoint, const uint8_t *bytes, size_t length) {
    Event e = {.endpoint = endpoint, .timestamp = 0, .length = length};
    memcpy(e.bytes, bytes, length);
    push(e);
}
HOOK int MockConnected(int32_t id) { Endpoint *e = find(id); return e ? connected[e - endpoints] : -1; }
HOOK int MockSendCount(void) { return sendCount; }
HOOK int32_t MockLastSendDestination(void) { return lastSendDestination; }
HOOK double MockLastSendTime(void) { return lastSendTime; }
HOOK size_t MockLastSendLength(void) { return lastSendLength; }
HOOK const uint8_t *MockLastSendBytes(void) { return lastSendBytes; }
HOOK int MockEmitCount(void) { return emitCount; }
HOOK int32_t MockLastEmitSource(void) { return lastEmitSource; }
HOOK size_t MockLastEmitLength(void) { return lastEmitLength; }
HOOK const uint8_t *MockLastEmitBytes(void) { return lastEmitBytes; }
HOOK int MockEndpointCount(void) {
    int n = 0;
    for (int i = 0; i < MAX_ENDPOINTS; i++) if (endpoints[i].used) n++;
    return n;
}
HOOK int MockHasEndpoint(int32_t id) { return find(id) != NULL; }
HOOK double MockNow(void) { return now(); }
