/*
 * A platform library for the tests: it implements just enough of the
 * platform contract (the core table's start, stop and event pump, the Wi-Fi
 * extension and an in-memory secret store) to behave as a machine with one
 * Wi-Fi interface and a few networks in range, and exports hooks the tests
 * use to look at what the framework asked and to change the surroundings.
 * With MOCK_NO_WIFI set in the environment it offers no Wi-Fi extension.
 */
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "TKP.h"
#include "TKPWiFi.h"
#include "TKPSecrets.h"

#define IFACE "wlan0"
#define MAX_EVENTS 64

enum Kind { kScan, kJoin, kLink };

typedef struct Event {
    enum Kind kind;
    uint64_t request;
    TKPStatus status;
} Event;

typedef struct Net {
    const char *ssid, *bssid;
    int rssi;
    uint32_t channel;
    TKPWiFiBand band;
    TKPWiFiSecurity security;
} Net;

static const Net world[] = {
    {"HomeNet", "02:00:00:00:00:01", -50, 6, kTKPWiFiBand2GHz, kTKPWiFiSecurityWPA2Personal},
    {"HomeNet", "02:00:00:00:00:02", -70, 11, kTKPWiFiBand2GHz, kTKPWiFiSecurityWPA2Personal},
    {"CafeOpen", "02:00:00:00:00:03", -60, 36, kTKPWiFiBand5GHz, kTKPWiFiSecurityOpen},
    {"", "02:00:00:00:00:04", -80, 1, kTKPWiFiBand2GHz, kTKPWiFiSecurityWPA2Personal},
};
#define WORLD_COUNT (sizeof(world) / sizeof(world[0]))

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static Event queue[MAX_EVENTS];
static size_t head, tail;
static TKPWiFiHandler handler;
static bool powered = true;
static bool joined;
static Net current;
static char currentSsid[64], currentBssid[32];
static TKPStatus scanStatus = kTKPStatusSuccess, joinStatus = kTKPStatusSuccess;
static int scanCount, joinCount, leaveCount;
static char lastJoinSsid[64], lastJoinPassphrase[64];
static bool lastJoinHadPassphrase;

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
        switch (e.kind) {
        case kScan: {
            TKPWiFiNetwork nets[WORLD_COUNT];
            for (size_t i = 0; i < WORLD_COUNT; i++) {
                nets[i] = (TKPWiFiNetwork){.size = sizeof(TKPWiFiNetwork), .ssid = world[i].ssid, .bssid = world[i].bssid,
                                           .rssi = world[i].rssi, .channel = world[i].channel, .band = world[i].band, .security = world[i].security};
            }
            if (handler.scanFinished) handler.scanFinished(handler.context, e.request, IFACE, e.status == kTKPStatusSuccess ? nets : NULL,
                                                           e.status == kTKPStatusSuccess ? WORLD_COUNT : 0, e.status);
            break;
        }
        case kJoin: if (handler.joinFinished) handler.joinFinished(handler.context, e.request, IFACE, e.status); break;
        case kLink: if (handler.linkChanged) handler.linkChanged(handler.context, IFACE); break;
        }
    }
    return count;
}

static TKPStatus initialize(const TKPHost *host) { (void)host; return kTKPStatusSuccess; }
static void shutdown_platform(void) {}

static void setHandler(const TKPWiFiHandler *h) { handler = *h; }

static size_t interfaceNames(char ***names) {
    char **list = malloc(sizeof(char *));
    list[0] = strdup(IFACE);
    *names = list;
    return 1;
}
static char *hardwareAddress(const char *interface) { (void)interface; return strdup("00:11:22:33:44:55"); }
static bool power(const char *interface) { (void)interface; return powered; }
static TKPStatus setPower(const char *interface, bool on) {
    (void)interface;
    powered = on;
    if (!on) joined = false;
    push((Event){.kind = kLink});
    return kTKPStatusSuccess;
}
static TKPStatus scan(uint64_t request, const char *interface) {
    (void)interface;
    scanCount++;
    if (!powered) return kTKPStatusUnavailable;
    push((Event){.kind = kScan, .request = request, .status = scanStatus});
    return kTKPStatusSuccess;
}
static TKPStatus join(uint64_t request, const char *interface, const char *ssid, const char *passphrase) {
    (void)interface;
    joinCount++;
    strncpy(lastJoinSsid, ssid, 63);
    lastJoinHadPassphrase = passphrase != NULL;
    strncpy(lastJoinPassphrase, passphrase ? passphrase : "", 63);
    if (joinStatus == kTKPStatusSuccess) {
        for (size_t i = 0; i < WORLD_COUNT; i++) {
            if (strcmp(world[i].ssid, ssid) == 0) { current = world[i]; break; }
        }
        strncpy(currentSsid, ssid, 63); strncpy(currentBssid, current.bssid, 31);
        joined = true;
        push((Event){.kind = kLink});
    }
    push((Event){.kind = kJoin, .request = request, .status = joinStatus});
    return kTKPStatusSuccess;
}
static void leave(const char *interface) {
    (void)interface;
    leaveCount++;
    joined = false;
    push((Event){.kind = kLink});
}
static bool currentNetwork(const char *interface, TKPWiFiNetwork *network, char *ssidBuffer, size_t ssidCapacity, char *bssidBuffer, size_t bssidCapacity) {
    (void)interface;
    if (!joined || !powered) return false;
    strncpy(ssidBuffer, currentSsid, ssidCapacity - 1); ssidBuffer[ssidCapacity - 1] = 0;
    strncpy(bssidBuffer, currentBssid, bssidCapacity - 1); bssidBuffer[bssidCapacity - 1] = 0;
    network->ssid = ssidBuffer; network->bssid = bssidBuffer;
    network->rssi = current.rssi; network->channel = current.channel; network->band = current.band; network->security = current.security;
    return true;
}

static TKPWiFiInterface wifi = {
    .size = sizeof(TKPWiFiInterface), .version = kTKPWiFiVersion, .setHandler = setHandler, .interfaceNames = interfaceNames,
    .hardwareAddress = hardwareAddress, .power = power, .setPower = setPower, .scan = scan, .join = join, .leave = leave,
    .currentNetwork = currentNetwork,
};

/* The secret store keeps a few values in memory. */
#define MAX_SECRETS 16
static struct { char key[160]; uint8_t bytes[128]; size_t length; bool used; } secrets[MAX_SECRETS];
static TKPStatus secretSet(const char *service, const char *account, const void *bytes, size_t length) {
    char key[160];
    snprintf(key, sizeof key, "%s|%s", service, account);
    int slot = -1;
    for (int i = 0; i < MAX_SECRETS; i++) {
        if (secrets[i].used && strcmp(secrets[i].key, key) == 0) { slot = i; break; }
        if (!secrets[i].used && slot < 0) slot = i;
    }
    if (slot < 0 || length > sizeof secrets[0].bytes) return kTKPStatusNoMemory;
    secrets[slot].used = true;
    strcpy(secrets[slot].key, key);
    memcpy(secrets[slot].bytes, bytes, length);
    secrets[slot].length = length;
    return kTKPStatusSuccess;
}
static TKPStatus secretCopy(const char *service, const char *account, void **bytes, size_t *length, bool *found) {
    char key[160];
    snprintf(key, sizeof key, "%s|%s", service, account);
    *found = false;
    for (int i = 0; i < MAX_SECRETS; i++) {
        if (secrets[i].used && strcmp(secrets[i].key, key) == 0) {
            *bytes = malloc(secrets[i].length ? secrets[i].length : 1);
            memcpy(*bytes, secrets[i].bytes, secrets[i].length);
            *length = secrets[i].length;
            *found = true;
        }
    }
    return kTKPStatusSuccess;
}
static TKPStatus secretRemove(const char *service, const char *account) {
    char key[160];
    snprintf(key, sizeof key, "%s|%s", service, account);
    for (int i = 0; i < MAX_SECRETS; i++) if (secrets[i].used && strcmp(secrets[i].key, key) == 0) secrets[i].used = false;
    return kTKPStatusSuccess;
}
static TKPSecretsInterface secretStore = {.size = sizeof(TKPSecretsInterface), .version = kTKPSecretsVersion, .set = secretSet, .copy = secretCopy, .remove = secretRemove};

static const void *extension(const char *name, uint32_t version) {
    (void)version;
    if (strcmp(name, kTKPWiFiExtension) == 0) return getenv("MOCK_NO_WIFI") ? NULL : &wifi;
    if (strcmp(name, kTKPSecretsExtension) == 0) return getenv("MOCK_NO_SECRETS") ? NULL : &secretStore;
    return NULL;
}

static void release(void *pointer) {
    free(pointer);
}

static TKPInterface core = {
    .size = sizeof(TKPInterface), .version = kTKPVersion, .name = "mock", .implementationVersion = "1",
    .initialize = initialize, .shutdown = shutdown_platform, .pumpEvents = pump, .extension = extension, .free = release,
};

__attribute__((visibility("default"))) const TKPInterface *TKPGetInterface(uint32_t version) { (void)version; return &core; }

/* Hooks for the tests. */
#define HOOK __attribute__((visibility("default")))
HOOK void MockReset(void) {
    pthread_mutex_lock(&lock); head = tail = 0; pthread_mutex_unlock(&lock);
    powered = true; joined = false;
    scanStatus = joinStatus = kTKPStatusSuccess;
    scanCount = joinCount = leaveCount = 0;
    lastJoinSsid[0] = lastJoinPassphrase[0] = 0;
    lastJoinHadPassphrase = false;
}
HOOK void MockSetScanStatus(int status) { scanStatus = (TKPStatus)status; }
HOOK void MockSetJoinStatus(int status) { joinStatus = (TKPStatus)status; }
HOOK int MockScanCount(void) { return scanCount; }
HOOK int MockJoinCount(void) { return joinCount; }
HOOK int MockLeaveCount(void) { return leaveCount; }
HOOK const char *MockLastJoinSsid(void) { return lastJoinSsid; }
HOOK const char *MockLastJoinPassphrase(void) { return lastJoinPassphrase; }
HOOK int MockLastJoinHadPassphrase(void) { return lastJoinHadPassphrase; }
HOOK int MockPowered(void) { return powered; }
/* Moves the interface onto one of the networks in range, as if another program had joined it. */
HOOK void MockExternalJoin(int index) {
    current = world[index];
    strncpy(currentSsid, current.ssid, 63); strncpy(currentBssid, current.bssid, 31);
    joined = true;
    push((Event){.kind = kLink});
}
HOOK void MockExternalRoam(int index) { MockExternalJoin(index); }
HOOK void MockExternalLeave(void) { joined = false; push((Event){.kind = kLink}); }
