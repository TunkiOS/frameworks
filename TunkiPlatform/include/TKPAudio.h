/*
 * Audio output and input as streams of sample frames. An optional extension
 * named "audio". A stream asks for or delivers frames from a callback the
 * platform runs on its own audio thread, so the callback must not block and
 * must not touch the loop; hand data to the loop with `postCallback`.
 */
#ifndef TKP_AUDIO_H
#define TKP_AUDIO_H

#include "TKP.h"

#ifdef __cplusplus
extern "C" {
#endif

#define kTKPAudioExtension "audio"
#define kTKPAudioVersion 1

/** A stream the platform is running. */
typedef struct __TKPAudioStream *TKPAudioStreamRef;

typedef TKP_ENUM(int32_t, TKPAudioDirection) {
    kTKPAudioOutput = 0,
    kTKPAudioInput = 1,
};

typedef TKP_ENUM(int32_t, TKPSampleFormat) {
    /** 32-bit floating point samples from -1 to 1, interleaved. */
    kTKPSampleFloat32 = 0,
    /** Signed 16-bit samples, interleaved. */
    kTKPSampleInt16 = 1,
};

typedef struct TKPAudioFormat {
    uint32_t size;
    TKPSampleFormat sampleFormat;
    double sampleRate;
    uint32_t channels;
} TKPAudioFormat;

/**
 * Runs on the audio thread. An output stream fills `frames` frames into
 * `buffer`; an input stream finds `frames` frames in it.
 */
typedef void (*TKPAudioCallback)(void *context, void *buffer, uint32_t frames);

typedef struct TKPAudioInterface {
    uint32_t size;
    uint32_t version;
    /** The format the platform would choose for a direction, which a stream may ask for as it is. */
    TKPStatus (*preferredFormat)(TKPAudioDirection direction, TKPAudioFormat *format);
    /** Opens a stream, stopped. The platform may convert between the format asked for and the device's. */
    TKPStatus (*streamCreate)(TKPAudioDirection direction, const TKPAudioFormat *format, TKPAudioCallback callback, void *context, TKPAudioStreamRef *stream);
    TKPStatus (*streamStart)(TKPAudioStreamRef stream);
    void (*streamStop)(TKPAudioStreamRef stream);
    void (*streamDestroy)(TKPAudioStreamRef stream);
    /** The delay between a frame being written and heard, or heard and read, in seconds. */
    double (*streamLatency)(TKPAudioStreamRef stream);
} TKPAudioInterface;

#ifdef __cplusplus
}
#endif

#endif
