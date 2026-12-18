/*
 * A platform library for the tests: it implements the core table's start,
 * stop and event pump and the Wi-Fi extension, as a machine with one
 * interface, "wlan0", that is on the network "Office" and sees four access
 * points. The environment variable MOCK_NO_WIFI makes the extension absent.
 * Hooks let the tests look at what the framework asked for.
 */
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "TKP.h"
#include "TKPWiFi.h"

#define MAX_EVENTS 32
enum Kind { kScan, kJoin };
typedef struct Event { enum Kind kind; uint64_t request; TKPStatus status; } Event;

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static Event queue[MAX_EVENTS];
static size_t head, tail;
static TKPWiFiHandler handler;
static bool powered = true, onNetwork = true;
static int scans, joins, powerChanges;
static char lastJoinSSID[64], lastJoinPassphrase[64], lastScanInterface[32];

typedef struct Seen { const char *ssid, *bssid; int rssi; uint32_t channel; TKPWiFiBand band; TKPWiFiSecurity security; } Seen;
static const Seen seen[] = {
    {"Office", "02:00:00:00:00:01", -50, 6, kTKPWiFiBand2GHz, kTKPWiFiSecurityWPA2Personal},
    {"Office", "02:00:00:00:00:02", -70, 36, kTKPWiFiBand5GHz, kTKPWiFiSecurityWPA2Personal},
    {"Pier", "02:00:00:00:00:03", -60, 1, kTKPWiFiBand2GHz, kTKPWiFiSecurityOpen},
    {"Legacy", "02:00:00:00:00:04", -80, 11, kTKPWiFiBand2GHz, kTKPWiFiSecurityWPAPersonal},
};

static void push(Event event) {
    pthread_mutex_lock(&lock);
    queue[tail % MAX_EVENTS] = event;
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
        if (e.kind == kScan && handler.scanFinished) {
            TKPWiFiNetwork list[4];
            for (size_t i = 0; i < 4; i++) {
                list[i] = (TKPWiFiNetwork){sizeof(TKPWiFiNetwork), seen[i].ssid, seen[i].bssid, seen[i].rssi, seen[i].channel, seen[i].band, seen[i].security};
            }
            handler.scanFinished(handler.context, e.request, "wlan0", e.status == kTKPStatusSuccess ? list : NULL, e.status == kTKPStatusSuccess ? 4 : 0, e.status);
        } else if (e.kind == kJoin && handler.joinFinished) {
            handler.joinFinished(handler.context, e.request, "wlan0", e.status);
        }
    }
    return count;
}

static TKPStatus initialize(const TKPHost *host) { (void)host; return kTKPStatusSuccess; }
static void shutdown_platform(void) {}
static void release(void *pointer) { free(pointer); }

static void setHandler(const TKPWiFiHandler *h) { handler = *h; }
static size_t interfaceNames(char ***names) {
    char **list = malloc(sizeof(char *));
    list[0] = strdup("wlan0");
    *names = list;
    return 1;
}
static char *hardwareAddress(const char *interface) { (void)interface; return strdup("02:00:00:00:00:99"); }
static bool power(const char *interface) { (void)interface; return powered; }
static TKPStatus setPower(const char *interface, bool on) {
    (void)interface;
    powered = on; powerChanges++;
    if (!on) onNetwork = false;
    return kTKPStatusSuccess;
}
static TKPStatus scan(uint64_t request, const char *interface) {
    if (!powered) return kTKPStatusUnavailable;
    scans++;
    strncpy(lastScanInterface, interface, sizeof lastScanInterface - 1);
    push((Event){kScan, request, kTKPStatusSuccess});
    return kTKPStatusSuccess;
}
static TKPStatus join(uint64_t request, const char *interface, const char *ssid, const char *passphrase) {
    (void)interface;
    if (!powered) return kTKPStatusUnavailable;
    joins++;
    strncpy(lastJoinSSID, ssid, sizeof lastJoinSSID - 1);
    strncpy(lastJoinPassphrase, passphrase ? passphrase : "", sizeof lastJoinPassphrase - 1);
    bool open = strcmp(ssid, "Pier") == 0;
    bool known = open || strcmp(ssid, "Office") == 0 || strcmp(ssid, "Legacy") == 0;
    bool good = known && (open || (passphrase && strcmp(passphrase, "correct horse") == 0));
    if (good) onNetwork = true;
    push((Event){kJoin, request, good ? kTKPStatusSuccess : kTKPStatusUnavailable});
    return kTKPStatusSuccess;
}
static void leave(const char *interface) { (void)interface; onNetwork = false; }
static bool currentNetwork(const char *interface, TKPWiFiNetwork *network, char *ssidBuffer, size_t ssidCapacity, char *bssidBuffer, size_t bssidCapacity) {
    (void)interface;
    if (!onNetwork || !powered) return false;
    snprintf(ssidBuffer, ssidCapacity, "%s", "Office");
    snprintf(bssidBuffer, bssidCapacity, "%s", seen[0].bssid);
    *network = (TKPWiFiNetwork){sizeof(TKPWiFiNetwork), ssidBuffer, bssidBuffer, seen[0].rssi, seen[0].channel, seen[0].band, seen[0].security};
    return true;
}

static TKPWiFiInterface radio = {
    .size = sizeof(TKPWiFiInterface), .version = kTKPWiFiVersion,
    .setHandler = setHandler, .interfaceNames = interfaceNames, .hardwareAddress = hardwareAddress,
    .power = power, .setPower = setPower, .scan = scan, .join = join, .leave = leave, .currentNetwork = currentNetwork,
};

static const void *extension(const char *name, uint32_t version) {
    (void)version;
    if (getenv("MOCK_NO_WIFI")) return NULL;
    return strcmp(name, kTKPWiFiExtension) == 0 ? &radio : NULL;
}

static TKPInterface core = {
    .size = sizeof(TKPInterface), .version = kTKPVersion, .name = "mock", .implementationVersion = "1",
    .initialize = initialize, .shutdown = shutdown_platform, .free = release, .pumpEvents = pump, .extension = extension,
};

__attribute__((visibility("default"))) const TKPInterface *TKPGetInterface(uint32_t version) { (void)version; return &core; }

/* Hooks for the tests. */
#define HOOK __attribute__((visibility("default")))
HOOK void MockReset(void) {
    pthread_mutex_lock(&lock); head = tail = 0; pthread_mutex_unlock(&lock);
    powered = true; onNetwork = true; scans = joins = powerChanges = 0;
    lastJoinSSID[0] = lastJoinPassphrase[0] = lastScanInterface[0] = 0;
}
HOOK int MockScanCount(void) { return scans; }
HOOK int MockJoinCount(void) { return joins; }
HOOK int MockPowerChanges(void) { return powerChanges; }
HOOK const char *MockLastJoinSSID(void) { return lastJoinSSID; }
HOOK const char *MockLastJoinPassphrase(void) { return lastJoinPassphrase; }
HOOK const char *MockLastScanInterface(void) { return lastScanInterface; }
HOOK void MockSetPowered(int on) { powered = on; if (!on) onNetwork = false; }
