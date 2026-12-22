/*
 * A platform library for the tests: a device that has a location, and a person who is asked before a program may
 * know it. The tests look the mock... functions up by name and call them to change where the device is and what the
 * person answers. Callbacks are made inside pumpEvents, as the platform's contract says.
 */
#include <pthread.h>
#include <string.h>
#include "TKP.h"
#include "TKPLocation.h"
#include "TKPPermissions.h"

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static const TKPLocationHandler *locationHandler;
static const TKPPermissionsHandler *permissionsHandler;
static TKPPermissionStatus permission = kTKPPermissionStatusNotDetermined;
static TKPPermissionStatus answer = kTKPPermissionStatusAllowed;
static bool isAsked, isUpdating, hasFix, hasFailed;
static double accuracyAsked = -1;
static TKPLocationFix fix;

void mockMove(double latitude, double longitude) {
    pthread_mutex_lock(&lock);
    fix = (TKPLocationFix){sizeof fix, latitude, longitude, 20, 5, -1, 90, 1000};
    hasFix = true;
    pthread_mutex_unlock(&lock);
}

void mockFail(void) { hasFailed = true; }
void mockAnswer(int32_t status) { answer = status; }
void mockChangePermission(int32_t status) {
    answer = status;
    isAsked = true;
}
/** The accuracy updates are made at, or -1 while there are none. */
double mockAccuracy(void) { return isUpdating ? accuracyAsked : -1; }

static TKPStatus locationStart(const TKPLocationHandler *handler) {
    locationHandler = handler;
    return kTKPStatusSuccess;
}
static TKPStatus startUpdates(double accuracy) {
    accuracyAsked = accuracy;
    isUpdating = true;
    return kTKPStatusSuccess;
}
static void stopUpdates(void) { isUpdating = false; }
static const TKPLocationInterface location = {
    .size = sizeof location, .version = kTKPLocationVersion, .start = locationStart, .startUpdates = startUpdates, .stopUpdates = stopUpdates};

static TKPStatus permissionsStart(const TKPPermissionsHandler *handler) {
    permissionsHandler = handler;
    return kTKPStatusSuccess;
}
static TKPPermissionStatus status(TKPPermission asked) { return permission; }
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
        permission = answer;
        permissionsHandler->statusChanged(permissionsHandler->context, kTKPPermissionLocation, permission);
    }
    if (isUpdating && hasFailed) {
        hasFailed = false;
        locationHandler->failed(locationHandler->context, kTKPStatusUnavailable);
    }
    pthread_mutex_lock(&lock);
    bool isNew = isUpdating && hasFix;
    TKPLocationFix found = fix;
    if (isNew) hasFix = false;
    pthread_mutex_unlock(&lock);
    if (isNew) locationHandler->fixUpdated(locationHandler->context, &found);
    return 0;
}

static const void *extension(const char *name, uint32_t version) {
    if (strcmp(name, kTKPLocationExtension) == 0) return &location;
    if (strcmp(name, kTKPPermissionsExtension) == 0) return &permissions;
    return NULL;
}

const TKPInterface *TKPGetInterface(uint32_t version) {
    static TKPInterface table = {
        .size = sizeof table, .version = kTKPVersion, .name = "mock", .initialize = initialize, .pumpEvents = pumpEvents, .extension = extension};
    return &table;
}
