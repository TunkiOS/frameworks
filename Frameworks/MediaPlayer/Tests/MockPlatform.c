/*
 * A platform library for the tests: a desktop with media controls and media keys. The tests look the mock... functions up by
 * name, to see what the controls show and to press a key. Callbacks are made inside pumpEvents, as the platform's contract
 * says.
 */
#include <pthread.h>
#include <stdio.h>
#include <string.h>
#include "TKP.h"
#include "TKPDesktop.h"

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static const TKPDesktopHandler *handler;
static char shown[256] = "nothing";
static int pressed = -1;

/** What the controls show. */
void mockShown(char *result, size_t size) {
    pthread_mutex_lock(&lock);
    strlcpy(result, shown, size);
    pthread_mutex_unlock(&lock);
}

/** Presses a media key. */
void mockPress(int key) {
    pthread_mutex_lock(&lock);
    pressed = key;
    pthread_mutex_unlock(&lock);
}

static TKPStatus start(const TKPDesktopHandler *given) {
    handler = given;
    return kTKPStatusSuccess;
}
static TKPStatus setNowPlaying(const char *title, const char *artist, double duration, double position, bool playing) {
    pthread_mutex_lock(&lock);
    snprintf(shown, sizeof shown, "%s|%s|%g|%g|%s", title, artist, duration, position, playing ? "playing" : "paused");
    pthread_mutex_unlock(&lock);
    return kTKPStatusSuccess;
}
static void clearNowPlaying(void) {
    pthread_mutex_lock(&lock);
    strlcpy(shown, "nothing", sizeof shown);
    pthread_mutex_unlock(&lock);
}
static const TKPDesktopInterface desktop = {.size = sizeof desktop, .version = kTKPDesktopVersion, .start = start,
                                            .setNowPlaying = setNowPlaying, .clearNowPlaying = clearNowPlaying};

static TKPStatus initialize(const TKPHost *host) { return kTKPStatusSuccess; }

static size_t pumpEvents(double timeout) {
    pthread_mutex_lock(&lock);
    int key = pressed;
    pressed = -1;
    pthread_mutex_unlock(&lock);
    if (key >= 0) handler->mediaKeyPressed(handler->context, (TKPMediaKey)key);
    return 0;
}

static const void *extension(const char *name, uint32_t version) { return strcmp(name, kTKPDesktopExtension) == 0 ? &desktop : NULL; }

const TKPInterface *TKPGetInterface(uint32_t version) {
    static TKPInterface table = {
        .size = sizeof table, .version = kTKPVersion, .name = "mock", .initialize = initialize, .pumpEvents = pumpEvents, .extension = extension};
    return &table;
}
