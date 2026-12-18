/* Checks any platform implementation through its table: build it against the
 * library under test and run it. */
#include "TKP.h"
#include "TKPBluetooth.h"
#include "TKPDisplay.h"
#include "TKPNetwork.h"
#include "TKPStorage.h"
#include "TKPWiFi.h"

#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static int failures;
#define CHECK(condition) do { if (!(condition)) { printf("FAIL line %d: %s\n", __LINE__, #condition); failures++; } } while (0)

static int watched_ready;
static void on_ready(void *context, int descriptor, TKPWatchEvents events) {
    char byte;
    (void)context;
    if ((events & kTKPWatchReadable) && read(descriptor, &byte, 1) == 1) watched_ready++;
}

static int events, resized, redraws, wakes, fired;
static void deliver(void *context, const TKPEvent *event) {
    (void)context;
    events++;
    if (event->type == kTKPEventWindowResized) resized++;
    if (event->type == kTKPEventWindowRedraw) redraws++;
    if (event->type == kTKPEventWake) wakes++;
}
static void tick(void *context) { (void)context; fired++; }
static int frames;
static double last_target;
static void on_frame(void *context, double timestamp, double target) { (void)context; frames++; last_target = target; (void)timestamp; }

static int posted;
static void on_post(void *context) { posted += *(int *)context; }
static const TKPInterface *loop_platform;
static void on_stop(void *context) { (void)context; loop_platform->stop(); }
static void *other_thread(void *argument) {
    static int one = 1;
    loop_platform->postCallback(on_post, &one);
    loop_platform->postCallback(on_stop, NULL);
    return argument;
}
static int keys_seen;
static bool count_key(void *context, const char *key) { (void)context; (void)key; keys_seen++; return true; }

int main(void) {
    CHECK(TKPGetInterface(0) == NULL);
    const TKPInterface *platform = TKPGetInterface(kTKPVersion);
    CHECK(platform && platform->version == kTKPVersion && platform->size >= sizeof(TKPInterface));
    if (!platform) return 1;
    CHECK(TKPGetInterface(kTKPVersion + 5) == platform);

    TKPHost host = { sizeof host, NULL, deliver };
    CHECK(platform->initialize(&host) == kTKPStatusSuccess);

    double t0 = platform->monotonicTime();
    CHECK(platform->monotonicTime() >= t0);

    /* An empty loop returns after its timeout with nothing delivered. */
    CHECK(platform->pumpEvents(0.01) == 0);
    CHECK(platform->monotonicTime() - t0 >= 0.009);

    /* Windows: frame changes become events. */
    TKPWindowRef window = NULL;
    TKPWindowConfig config = { sizeof config, "title", { { 10, 20 }, { 300, 200 } }, true, false };
    CHECK(platform->windowCreate(&config, &window) == kTKPStatusSuccess && window);
    TKPRect frame = platform->windowGetFrame(window);
    CHECK(frame.origin.x == 10 && frame.size.height == 200);
    platform->windowSetFrame(window, (TKPRect){ { 10, 20 }, { 400, 250 } });
    platform->windowRequestRedraw(window);
    CHECK(platform->pumpEvents(0) == 2 && resized == 1 && redraws == 1);
    platform->windowSetTitle(window, "changed");
    TKPSurfaceKind kind = kTKPSurfaceX11;
    CHECK(platform->windowNativeSurface(window, &kind) == NULL && kind == kTKPSurfaceNone);
    platform->windowDestroy(window);

    /* Timers fire once, or repeat until cancelled. */
    TKPTimerRef once = NULL, again = NULL;
    CHECK(platform->timerCreate(0.01, false, tick, NULL, &once) == kTKPStatusSuccess);
    CHECK(platform->pumpEvents(0.2) >= 1 && fired == 1);
    CHECK(platform->pumpEvents(0.03) == 0 && fired == 1);
    CHECK(platform->timerCreate(0.01, true, tick, NULL, &again) == kTKPStatusSuccess);
    platform->pumpEvents(0.05);
    platform->pumpEvents(0.05);
    CHECK(fired >= 3);
    platform->timerCancel(again);
    int before = fired;
    platform->pumpEvents(0.05);
    CHECK(fired == before);

    /* wake ends a wait early. */
    platform->wake();
    CHECK(platform->pumpEvents(-1) == 1 && wakes == 1);

    /* The clipboard holds text. */
    CHECK(platform->clipboardCopyText() == NULL);
    CHECK(platform->clipboardSetText("héllo") == kTKPStatusSuccess);
    char *text = platform->clipboardCopyText();
    CHECK(text && strcmp(text, "héllo") == 0);
    platform->free(text);
    CHECK(platform->clipboardSetText(NULL) == kTKPStatusInvalid);

    TKPDisplayInfo info;
    CHECK(platform->displayCount() >= 1 && platform->displayInfo(0, &info) == kTKPStatusSuccess && info.scale > 0);
    CHECK(platform->displayInfo(99, &info) == kTKPStatusInvalid);

    /* Entropy and logging. */
    unsigned char random_a[16] = { 0 }, random_b[16] = { 0 };
    CHECK(platform->randomBytes(random_a, 16) == kTKPStatusSuccess && platform->randomBytes(random_b, 16) == kTKPStatusSuccess);
    CHECK(memcmp(random_a, random_b, 16) != 0);
    CHECK(platform->randomBytes(NULL, 4) == kTKPStatusInvalid && platform->randomBytes(NULL, 0) == kTKPStatusSuccess);
    platform->log(kTKPLogDebug, "tests", "log works");
    CHECK(platform->implementationVersion && platform->implementationVersion[0]);

    /* Work posted from another thread runs on the loop's thread, and stop ends run. */
    loop_platform = platform;
    int local = 5;
    CHECK(platform->postCallback(on_post, &local) == kTKPStatusSuccess && platform->postCallback(NULL, NULL) == kTKPStatusInvalid);
    CHECK(platform->pumpEvents(0) == 1 && posted == 5);
    pthread_t thread;
    pthread_create(&thread, NULL, other_thread, NULL);
    platform->run();
    pthread_join(thread, NULL);
    CHECK(posted == 6);

    /* Extensions are found by name; an absent one is null. */
    CHECK(platform->extension("no-such-extension", 1) == NULL);
    CHECK(platform->extension(kTKPDisplayExtension, 0) == NULL);
    const TKPDisplayInterface *display = platform->extension(kTKPDisplayExtension, kTKPDisplayVersion);
    CHECK(display && display->version == kTKPDisplayVersion);
    /* Bluetooth and Wi-Fi tables, when present, name their version. */
    const TKPBluetoothInterface *bluetooth = platform->extension(kTKPBluetoothExtension, kTKPBluetoothVersion);
    CHECK(!bluetooth || bluetooth->version == kTKPBluetoothVersion);
    const TKPWiFiInterface *wifi = platform->extension(kTKPWiFiExtension, kTKPWiFiVersion);
    CHECK(!wifi || wifi->version == kTKPWiFiVersion);
    if (display) {
        TKPDisplayLinkRef link = NULL;
        CHECK(display->linkCreate(0, on_frame, NULL, &link) == kTKPStatusSuccess && link);
        CHECK(display->linkFrameDuration(link) > 0.004 && display->linkFrameDuration(link) < 0.05);
        display->linkStart(link);
        display->linkStart(link);
        for (int turn = 0; turn < 8; turn++) platform->pumpEvents(0.05);
        CHECK(frames >= 3);
        CHECK(last_target > platform->monotonicTime() - 0.1);
        display->linkStop(link);
        int stopped_at = frames;
        platform->pumpEvents(0.05);
        CHECK(frames == stopped_at);
        display->linkDestroy(link);
        CHECK(display->linkCreate(5, on_frame, NULL, &link) == kTKPStatusInvalid);

        TKPWindowRef shown = NULL;
        TKPWindowConfig shown_config = { sizeof shown_config, "frame", { { 0, 0 }, { 4, 4 } }, false, false };
        CHECK(platform->windowCreate(&shown_config, &shown) == kTKPStatusSuccess);
        uint32_t pixels[16] = { 0 };
        TKPPixelBuffer buffer = { sizeof buffer, pixels, 4, 4, 16, kTKPPixelBgra8 };
        CHECK(display->present(shown, &buffer) == kTKPStatusSuccess);
        buffer.stride = 8;
        CHECK(display->present(shown, &buffer) == kTKPStatusInvalid);
        CHECK(display->presentSurface(shown) == kTKPStatusSuccess);
        platform->windowDestroy(shown);
    }

    /* Storage keeps values by domain and key. */
    const TKPStorageInterface *storage = platform->extension(kTKPStorageExtension, kTKPStorageVersion);
    CHECK(storage != NULL);
    if (storage) {
        char directory[] = "/tmp/platform-storage-XXXXXX";
        CHECK(mkdtemp(directory) != NULL);
        setenv("TKP_STORAGE_DIRECTORY", directory, 1);
        bool found = true;
        size_t length = 99;
        CHECK(storage->get("keys", "missing", NULL, 0, &length, &found) == kTKPStatusSuccess && !found && length == 0);
        const unsigned char value[] = { 1, 2, 3, 4, 5 };
        CHECK(storage->set("keys", "a", value, sizeof value) == kTKPStatusSuccess);
        CHECK(storage->set("keys", "b", value, 2) == kTKPStatusSuccess);
        unsigned char back[8] = { 0 };
        CHECK(storage->get("keys", "a", back, sizeof back, &length, &found) == kTKPStatusSuccess && found && length == 5 && memcmp(back, value, 5) == 0);
        CHECK(storage->get("keys", "a", NULL, 0, &length, &found) == kTKPStatusSuccess && found && length == 5);
        CHECK(storage->get("keys", "a", back, 2, &length, &found) == kTKPStatusSuccess && length == 5);
        CHECK(storage->set("keys", "a", value, 3) == kTKPStatusSuccess);
        CHECK(storage->get("keys", "a", NULL, 0, &length, &found) == kTKPStatusSuccess && length == 3);
        keys_seen = 0;
        CHECK(storage->enumerate("keys", count_key, NULL) == kTKPStatusSuccess && keys_seen == 2);
        CHECK(storage->remove("keys", "a") == kTKPStatusSuccess && storage->remove("keys", "a") == kTKPStatusSuccess);
        CHECK(storage->get("keys", "a", NULL, 0, &length, &found) == kTKPStatusSuccess && !found);
        CHECK(storage->set("../escape", "a", value, 1) == kTKPStatusInvalid && storage->set("keys", "a/b", value, 1) == kTKPStatusInvalid);
        CHECK(storage->purgeDomain("keys") == kTKPStatusSuccess);
        keys_seen = 0;
        CHECK(storage->enumerate("keys", count_key, NULL) == kTKPStatusSuccess && keys_seen == 0);
        rmdir(directory);
    }
    CHECK(platform->extension(kTKPNetworkExtension, kTKPNetworkVersion) == NULL);

    /* A loop of the host's own can poll the platform's descriptor, and a watched descriptor runs in the turn. */
    {
        int fds[2];
        TKPWatchRef watch = NULL;
        CHECK(platform->pollDescriptor() >= 0);
        CHECK(platform->nextDeadline() < 0 || platform->nextDeadline() >= 0);
        CHECK(pipe(fds) == 0);
        CHECK(platform->watchDescriptor(fds[0], kTKPWatchReadable, on_ready, NULL, &watch) == kTKPStatusSuccess && watch);
        CHECK(platform->watchDescriptor(-1, kTKPWatchReadable, on_ready, NULL, &watch) == kTKPStatusInvalid);
        platform->pumpEvents(0);
        CHECK(watched_ready == 0);
        CHECK(write(fds[1], "x", 1) == 1);
        CHECK(platform->pumpEvents(1.0) >= 1 && watched_ready == 1);
        platform->unwatchDescriptor(watch);
        CHECK(write(fds[1], "y", 1) == 1);
        platform->pumpEvents(0.01);
        CHECK(watched_ready == 1);
        close(fds[0]);
        close(fds[1]);
        platform->wake();
        CHECK(platform->nextDeadline() == 0);
        platform->pumpEvents(0);
        TKPSurfaceKind kind = kTKPSurfaceSDL;
        CHECK(platform->nativeDisplay(&kind) == NULL && kind == kTKPSurfaceNone);
    }

    platform->shutdown();
    if (failures == 0) printf("ok\n");
    return failures != 0;
}
