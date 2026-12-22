/*
 * A platform library for the tests: a desktop that shows notifications, and a person who is asked before a program may show
 * any. The tests look the mock... functions up by name, to see what is shown and to choose from it. Callbacks are made
 * inside pumpEvents, as the platform's contract says.
 */
#include <pthread.h>
#include <stdio.h>
#include <string.h>
#include "TKP.h"
#include "TKPDesktop.h"
#include "TKPPermissions.h"

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static const TKPDesktopHandler *desktopHandler;
static const TKPPermissionsHandler *permissionsHandler;
static TKPPermissionStatus permission = kTKPPermissionStatusNotDetermined;
static bool isAsked, isChosen, hasAction;
static char chosen[64], action[64], text[512];

/** The last notification shown, or "closed" and its identifier. */
void mockShown(char *result, size_t size) {
    pthread_mutex_lock(&lock);
    strlcpy(result, text, size);
    pthread_mutex_unlock(&lock);
}

/** Chooses a notification, or one of its actions. */
void mockChoose(const char *identifier, const char *name) {
    pthread_mutex_lock(&lock);
    strlcpy(chosen, identifier, sizeof chosen);
    strlcpy(action, name ? name : "", sizeof action);
    hasAction = name != NULL;
    isChosen = true;
    pthread_mutex_unlock(&lock);
}

static TKPStatus desktopStart(const TKPDesktopHandler *handler) {
    desktopHandler = handler;
    return kTKPStatusSuccess;
}
static TKPStatus showNotification(const TKPNotification *notification) {
    pthread_mutex_lock(&lock);
    snprintf(text, sizeof text, "%s|%s|%s", notification->identifier, notification->title, notification->body);
    for (size_t i = 0; i < notification->actionCount * 2; i++) {
        strlcat(text, "|", sizeof text);
        strlcat(text, notification->actions[i], sizeof text);
    }
    pthread_mutex_unlock(&lock);
    return kTKPStatusSuccess;
}
static void closeNotification(const char *identifier) {
    pthread_mutex_lock(&lock);
    snprintf(text, sizeof text, "closed %s", identifier);
    pthread_mutex_unlock(&lock);
}
static const TKPDesktopInterface desktop = {.size = sizeof desktop, .version = kTKPDesktopVersion, .start = desktopStart,
                                            .showNotification = showNotification, .closeNotification = closeNotification};

static TKPStatus permissionsStart(const TKPPermissionsHandler *handler) {
    permissionsHandler = handler;
    return kTKPStatusSuccess;
}
static TKPPermissionStatus status(TKPPermission asked) { return asked == kTKPPermissionNotifications ? permission : kTKPPermissionStatusDenied; }
static TKPStatus request(TKPPermission asked) {
    isAsked = true;
    return kTKPStatusSuccess;
}
static const TKPPermissionsInterface permissions = {
    .size = sizeof permissions, .version = kTKPPermissionsVersion, .start = permissionsStart, .status = status, .request = request};

static TKPStatus initialize(const TKPHost *host) { return kTKPStatusSuccess; }

static size_t pumpEvents(double timeout) {
    if (isAsked) {
        isAsked = false;
        permission = kTKPPermissionStatusAllowed;
        permissionsHandler->statusChanged(permissionsHandler->context, kTKPPermissionNotifications, permission);
    }
    pthread_mutex_lock(&lock);
    bool isNew = isChosen;
    isChosen = false;
    pthread_mutex_unlock(&lock);
    if (isNew) desktopHandler->notificationActivated(desktopHandler->context, chosen, hasAction ? action : NULL);
    return 0;
}

static const void *extension(const char *name, uint32_t version) {
    if (strcmp(name, kTKPDesktopExtension) == 0) return &desktop;
    if (strcmp(name, kTKPPermissionsExtension) == 0) return &permissions;
    return NULL;
}

const TKPInterface *TKPGetInterface(uint32_t version) {
    static TKPInterface table = {
        .size = sizeof table, .version = kTKPVersion, .name = "mock", .initialize = initialize, .pumpEvents = pumpEvents, .extension = extension};
    return &table;
}
