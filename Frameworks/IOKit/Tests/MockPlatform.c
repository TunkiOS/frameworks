/*
 * A platform library for the tests: gamepads that the tests connect, move and remove, a battery they charge, and a machine they put to
 * sleep, all through the mock... functions, which they look up by name. Callbacks are made inside pumpEvents, as the platform's
 * contract says.
 */
#include <pthread.h>
#include <string.h>
#include "TKP.h"
#include "TKPDesktop.h"
#include "TKPInput.h"

typedef struct {
    enum { kConnection, kState, kSleep } kind;
    uint64_t identifier;
    bool flag;
    TKPGamepadState state;
} Event;

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static const TKPInputHandler *inputHandler;
static const TKPDesktopHandler *desktopHandler;
static Event events[32];
static size_t count;
static double level = -1;
static bool isOnBattery;
static uint32_t inhibitions[64];
static uint64_t lastToken;

static void add(Event event) {
    pthread_mutex_lock(&lock);
    if (count < sizeof events / sizeof *events) events[count++] = event;
    pthread_mutex_unlock(&lock);
}

/** Connects or removes a gamepad. */
void mockConnect(uint64_t identifier, bool isConnected) { add((Event){.kind = kConnection, .identifier = identifier, .flag = isConnected}); }
/** Moves a gamepad: its buttons as bits, its left stick and its right trigger. */
void mockMove(uint64_t identifier, uint32_t buttons, double x, double y, double trigger) {
    add((Event){.kind = kState, .identifier = identifier,
                .state = {.size = sizeof(TKPGamepadState), .buttons = buttons, .leftX = x, .leftY = y, .rightTrigger = trigger}});
}
/** Puts the machine to sleep, or wakes it. */
void mockSleep(bool isSleeping) { add((Event){.kind = kSleep, .flag = isSleeping}); }
/** Sets what is in the battery, and whether the machine runs on it. */
void mockCharge(double charge, bool runsOnBattery) { level = charge, isOnBattery = runsOnBattery; }
/** Everything that is kept from happening. */
uint32_t mockInhibitions(void) {
    uint32_t all = 0;
    for (size_t index = 0; index < 64; index++) all |= inhibitions[index];
    return all;
}

static TKPStatus startInput(const TKPInputHandler *given) {
    inputHandler = given;
    return kTKPStatusSuccess;
}
static const TKPInputInterface input = {.size = sizeof input, .version = kTKPInputVersion, .start = startInput};

static TKPStatus startDesktop(const TKPDesktopHandler *given) {
    desktopHandler = given;
    return kTKPStatusSuccess;
}
static TKPStatus inhibit(TKPInhibit what, const char *reason, uint64_t *token) {
    *token = ++lastToken;
    inhibitions[*token % 64] = what;
    return kTKPStatusSuccess;
}
static void uninhibit(uint64_t token) { inhibitions[token % 64] = 0; }
static bool onBattery(void) { return isOnBattery; }
static double batteryLevel(void) { return level; }
static const TKPDesktopInterface desktop = {.size = sizeof desktop, .version = kTKPDesktopVersion, .start = startDesktop, .inhibit = inhibit,
                                            .uninhibit = uninhibit, .onBattery = onBattery, .batteryLevel = batteryLevel};

static TKPStatus initialize(const TKPHost *host) { return kTKPStatusSuccess; }

static size_t pumpEvents(double timeout) {
    Event due[32];
    pthread_mutex_lock(&lock);
    size_t number = count;
    memcpy(due, events, sizeof due);
    count = 0;
    pthread_mutex_unlock(&lock);
    for (size_t index = 0; index < number; index++) {
        switch (due[index].kind) {
        case kConnection: inputHandler->gamepadConnected(inputHandler->context, due[index].identifier, "Gamepad", due[index].flag); break;
        case kState: inputHandler->gamepadChanged(inputHandler->context, due[index].identifier, &due[index].state); break;
        case kSleep: if (desktopHandler) desktopHandler->sleepChanged(desktopHandler->context, due[index].flag); break;
        }
    }
    return 0;
}

static const void *extension(const char *name, uint32_t version) {
    if (strcmp(name, kTKPInputExtension) == 0) return &input;
    return strcmp(name, kTKPDesktopExtension) == 0 ? &desktop : NULL;
}

const TKPInterface *TKPGetInterface(uint32_t version) {
    static TKPInterface table = {
        .size = sizeof table, .version = kTKPVersion, .name = "mock", .initialize = initialize, .pumpEvents = pumpEvents, .extension = extension};
    return &table;
}
