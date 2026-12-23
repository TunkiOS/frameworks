/*
 * A platform library for the tests: gamepads that the tests connect, move and remove through the mock... functions, which
 * they look up by name. Callbacks are made inside pumpEvents, as the platform's contract says.
 */
#include <pthread.h>
#include <string.h>
#include "TKP.h"
#include "TKPInput.h"

typedef struct {
    uint64_t identifier;
    char name[64];
    bool isConnection, isConnected;
    TKPGamepadState state;
} Event;

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static const TKPInputHandler *handler;
static Event events[32];
static size_t count;

static void add(Event event) {
    pthread_mutex_lock(&lock);
    if (count < sizeof events / sizeof *events) events[count++] = event;
    pthread_mutex_unlock(&lock);
}

/** Connects or removes a gamepad. */
void mockConnect(uint64_t identifier, const char *name, bool isConnected) {
    Event event = {.identifier = identifier, .isConnection = true, .isConnected = isConnected};
    strlcpy(event.name, name, sizeof event.name);
    add(event);
}

/** Moves a gamepad: its buttons as bits, its left stick and its left trigger. */
void mockMove(uint64_t identifier, uint32_t buttons, double x, double y, double trigger) {
    add((Event){.identifier = identifier, .state = {.size = sizeof(TKPGamepadState), .buttons = buttons, .leftX = x, .leftY = y, .leftTrigger = trigger}});
}

static TKPStatus start(const TKPInputHandler *given) {
    handler = given;
    return kTKPStatusSuccess;
}
static const TKPInputInterface input = {.size = sizeof input, .version = kTKPInputVersion, .start = start};

static TKPStatus initialize(const TKPHost *host) { return kTKPStatusSuccess; }

static size_t pumpEvents(double timeout) {
    Event due[32];
    pthread_mutex_lock(&lock);
    size_t number = count;
    memcpy(due, events, sizeof due);
    count = 0;
    pthread_mutex_unlock(&lock);
    for (size_t i = 0; i < number; i++) {
        if (due[i].isConnection) handler->gamepadConnected(handler->context, due[i].identifier, due[i].name, due[i].isConnected);
        else handler->gamepadChanged(handler->context, due[i].identifier, &due[i].state);
    }
    return 0;
}

static const void *extension(const char *name, uint32_t version) { return strcmp(name, kTKPInputExtension) == 0 ? &input : NULL; }

const TKPInterface *TKPGetInterface(uint32_t version) {
    static TKPInterface table = {
        .size = sizeof table, .version = kTKPVersion, .name = "mock", .initialize = initialize, .pumpEvents = pumpEvents, .extension = extension};
    return &table;
}
