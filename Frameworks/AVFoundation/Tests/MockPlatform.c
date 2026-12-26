/*
 * A platform library for the tests: a loudspeaker of 48000 Hz with two channels, and a microphone of 16000 Hz with one that hears a
 * steady 0.25. Each has a thread that asks for ten milliseconds at a time, as often as its rate says: one that was held up asks for
 * what it missed, as a device does that never stops. mockHeard says how many frames were played that weren't
 * silent, and mockOpen how many streams there are.
 */
#include <pthread.h>
#include <stdatomic.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#include "TKP.h"
#include "TKPAudio.h"

struct Stream {
    TKPAudioStreamConfig config;
    pthread_t thread;
    atomic_bool isRunning;
};
static atomic_int heard, streams;

int mockHeard(void) { return heard; }
int mockOpen(void) { return streams; }

static void *run(void *argument) {
    struct Stream *stream = argument;
    size_t frames = (size_t)(stream->config.format.sampleRate / 100), count = frames * stream->config.format.channels;
    float *samples = calloc(count, sizeof *samples);
    uint64_t due = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
    while (stream->isRunning) {
        for (size_t index = 0; index < count; index++) samples[index] = stream->config.direction == kTKPAudioInput ? 0.25f : 0;
        stream->config.render(stream->config.context, samples, frames);
        if (stream->config.direction == kTKPAudioOutput) {
            for (size_t index = 0; index < count; index += stream->config.format.channels) if (samples[index] != 0) heard++;
        }
        due += 10000000;
        uint64_t now = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
        if (due > now) usleep((useconds_t)((due - now) / 1000));
    }
    free(samples);
    return NULL;
}

static TKPStatus preferredFormat(TKPAudioDirection direction, TKPAudioFormat *format) {
    *format = (TKPAudioFormat){sizeof *format, kTKPSampleFloat32, direction == kTKPAudioInput ? 16000 : 48000, direction == kTKPAudioInput ? 1 : 2};
    return kTKPStatusSuccess;
}
static TKPStatus streamCreate(const TKPAudioStreamConfig *config, TKPAudioStreamRef *stream) {
    struct Stream *made = calloc(1, sizeof *made);
    made->config = *config;
    streams++;
    *stream = (TKPAudioStreamRef)made;
    return kTKPStatusSuccess;
}
static TKPStatus streamStart(TKPAudioStreamRef reference) {
    struct Stream *stream = (struct Stream *)reference;
    stream->isRunning = true;
    pthread_create(&stream->thread, NULL, run, stream);
    return kTKPStatusSuccess;
}
static void streamStop(TKPAudioStreamRef reference) {
    struct Stream *stream = (struct Stream *)reference;
    if (atomic_exchange(&stream->isRunning, false)) pthread_join(stream->thread, NULL);
}
static void streamDestroy(TKPAudioStreamRef reference) {
    streams--;
    free(reference);
}

static TKPStatus initialize(const TKPHost *host) { return kTKPStatusSuccess; }
static const void *extension(const char *name, uint32_t version) {
    static const TKPAudioInterface audio = {.size = sizeof audio, .version = kTKPAudioVersion, .preferredFormat = preferredFormat,
        .streamCreate = streamCreate, .streamStart = streamStart, .streamStop = streamStop, .streamDestroy = streamDestroy};
    return strcmp(name, kTKPAudioExtension) == 0 ? &audio : NULL;
}
const TKPInterface *TKPGetInterface(uint32_t version) {
    static const TKPInterface table = {.size = sizeof table, .version = kTKPVersion, .name = "mock", .initialize = initialize, .extension = extension};
    return &table;
}
