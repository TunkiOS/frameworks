// Tests of OpenAL through its public functions. With -DSYSTEM they run against the system's, which is how the expected
// values were found (macOS 27.0). Everything played is silent.
#import <Foundation/Foundation.h>
#import <OpenAL/OpenAL.h>

static int checks, failures;
#define CHECK(condition) do { checks++; if (!(condition)) { failures++; printf("FAILED line %d: %s\n", __LINE__, #condition); } } while (0)
/// Runs a statement and checks the error it leaves.
#define LEAVES(error, ...) do { alGetError(); __VA_ARGS__; ALenum left = alGetError(); checks++; \
    if (left != (error)) { failures++; printf("FAILED line %d: %s left %x\n", __LINE__, #__VA_ARGS__, left); } } while (0)

static short silence[44100];

static ALint integer(ALuint source, ALenum parameter) { ALint value = -9; alGetSourcei(source, parameter, &value); return value; }

/// Waits up to five seconds for a source's parameter to have a value.
static BOOL waitFor(ALuint source, ALenum parameter, ALint value) {
    for (int turn = 0; turn < 500; turn++) {
        if (integer(source, parameter) == value) return YES;
        usleep(10000);
    }
    return NO;
}

static void TestWithoutContext(void) {
    ALuint name = 0;
    LEAVES(AL_INVALID_OPERATION, alGenSources(1, &name));
    LEAVES(AL_INVALID_OPERATION, alGetFloat(AL_DOPPLER_FACTOR));
    LEAVES(AL_INVALID_OPERATION, alListenerf(AL_GAIN, 1));
    // Buffers belong to no context.
    LEAVES(AL_NO_ERROR, alGenBuffers(1, &name));
    LEAVES(AL_NO_ERROR, alDeleteBuffers(1, &name));
    CHECK(alcGetCurrentContext() == NULL);
    CHECK(alcMakeContextCurrent(NULL));
    CHECK(alcCreateContext(NULL, NULL) == NULL);
    CHECK(alcGetContextsDevice(NULL) == NULL);
    CHECK(strcmp(alGetString(AL_VERSION), "1.1") == 0);
}

static void TestNames(ALCdevice *device) {
    CHECK(strcmp(alGetString(AL_RENDERER), "Software") == 0);
    CHECK(strcmp(alGetString(AL_NO_ERROR), "No Error") == 0);
    CHECK(strcmp(alGetString(AL_INVALID_NAME), "Invalid Name") == 0);
    CHECK(strcmp(alGetString(AL_OUT_OF_MEMORY), "Out of Memory") == 0);
    LEAVES(AL_INVALID_ENUM, CHECK(alGetString(0x9999) == NULL));
    CHECK(strcmp(alcGetString(device, ALC_INVALID_DEVICE), "ALC Invalid Device") == 0);
    CHECK(alIsExtensionPresent("al_ext_offset"));
    CHECK(alIsExtensionPresent("AL_EXT_float32"));
    CHECK(alIsExtensionPresent("AL_EXT_SOURCE_NOTIFICATIONS"));
    CHECK(!alIsExtensionPresent("AL_EXT_MCFORMATS"));
    CHECK(alcIsExtensionPresent(device, "ALC_EXT_MAC_OSX"));
    CHECK(!alcIsExtensionPresent(device, "nope"));
    CHECK(alGetEnumValue("AL_GAIN") == AL_GAIN);
    CHECK(alGetEnumValue("AL_FORMAT_MONO_FLOAT32") == 0x10010);
    CHECK(alGetEnumValue("ALC_FREQUENCY") == ALC_FREQUENCY);
    CHECK(alGetEnumValue("nope") == -1);
    CHECK(alcGetEnumValue(device, "ALC_FREQUENCY") == ALC_FREQUENCY);
    CHECK(alGetProcAddress("alSourcePlay") != NULL);
    CHECK(alcGetProcAddress(device, "alcOpenDevice") != NULL);
    CHECK(alGetProcAddress("alBufferDataStatic") != NULL);
    CHECK(alGetProcAddress("alutInit") == NULL);
    CHECK(alGetProcAddress("nope") == NULL);
}

static void TestState(void) {
    CHECK(alGetFloat(AL_DOPPLER_FACTOR) == 1);
    CHECK(alGetFloat(AL_DOPPLER_VELOCITY) == 1);
    CHECK(fabsf(alGetFloat(AL_SPEED_OF_SOUND) - 343.3f) < 0.001);
    CHECK(alGetInteger(AL_DISTANCE_MODEL) == AL_INVERSE_DISTANCE_CLAMPED);
    LEAVES(AL_INVALID_VALUE, alGetInteger(AL_DOPPLER_FACTOR));
    LEAVES(AL_INVALID_VALUE, alDopplerFactor(-1));
    LEAVES(AL_INVALID_VALUE, alDopplerVelocity(0));
    LEAVES(AL_INVALID_VALUE, alSpeedOfSound(0));
    LEAVES(AL_INVALID_VALUE, alDistanceModel(5));
    LEAVES(AL_INVALID_VALUE, alEnable(1));
    LEAVES(AL_NO_ERROR, alDistanceModel(AL_NONE));
    CHECK(alGetInteger(AL_DISTANCE_MODEL) == AL_NONE);
    alDistanceModel(AL_INVERSE_DISTANCE_CLAMPED);
}

static void TestListener(void) {
    ALfloat values[6] = {9, 9, 9, 9, 9, 9};
    LEAVES(AL_NO_ERROR, alGetListenerfv(AL_ORIENTATION, values));
    CHECK(values[0] == 0 && values[1] == 0 && values[2] == -1 && values[3] == 0 && values[4] == 1 && values[5] == 0);
    LEAVES(AL_INVALID_ENUM, alGetListenerf(AL_POSITION, values));
    LEAVES(AL_INVALID_ENUM, alGetListenerfv(0x9999, values));
    LEAVES(AL_INVALID_VALUE, alListenerf(AL_GAIN, -1));
    LEAVES(AL_INVALID_ENUM, alListener3f(AL_ORIENTATION, 1, 2, 3));
    LEAVES(AL_INVALID_ENUM, alListeneri(AL_GAIN, 0));
    LEAVES(AL_INVALID_ENUM, alListenerf(AL_POSITION, 1));
    LEAVES(AL_NO_ERROR, alListener3i(AL_POSITION, 1, 2, 3));
    LEAVES(AL_NO_ERROR, alGetListener3f(AL_POSITION, values, values + 1, values + 2));
    CHECK(values[0] == 1 && values[1] == 2 && values[2] == 3);
    alListener3f(AL_POSITION, 0, 0, 0);
}

static void TestBuffers(void) {
    ALuint buffers[2], wrong = 99999;
    ALint value = -9;
    ALfloat number = -9;
    LEAVES(AL_NO_ERROR, alGenBuffers(2, buffers));
    LEAVES(AL_NO_ERROR, alGetBufferi(buffers[0], AL_SIZE, &value));
    CHECK(value == 0);
    LEAVES(AL_NO_ERROR, alBufferData(buffers[0], AL_FORMAT_STEREO16, silence, 4000, 22050));
    alGetBufferi(buffers[0], AL_FREQUENCY, &value); CHECK(value == 22050);
    alGetBufferi(buffers[0], AL_BITS, &value); CHECK(value == 16);
    alGetBufferi(buffers[0], AL_CHANNELS, &value); CHECK(value == 2);
    alGetBufferi(buffers[0], AL_SIZE, &value); CHECK(value == 4000);
    alGetBufferf(buffers[0], AL_FREQUENCY, &number); CHECK(number == 22050);
    LEAVES(AL_INVALID_ENUM, alGetBufferf(buffers[0], AL_BITS, &number));
    LEAVES(AL_INVALID_ENUM, alGetBufferi(buffers[0], 0x9999, &value));
    LEAVES(AL_INVALID_VALUE, alBufferData(buffers[0], 0x9999, silence, 400, 22050));
    LEAVES(AL_INVALID_VALUE, alBufferData(buffers[0], AL_FORMAT_MONO16, NULL, 400, 22050));
    LEAVES(AL_INVALID_VALUE, alBufferData(buffers[0], AL_FORMAT_MONO16, silence, 0, 22050));
    LEAVES(AL_INVALID_VALUE, alBufferData(wrong, AL_FORMAT_MONO16, silence, 400, 22050));
    LEAVES(AL_NO_ERROR, alBufferData(buffers[1], 0x10011, silence, 800, 22050));
    alGetBufferi(buffers[1], AL_BITS, &value); CHECK(value == 32);
    LEAVES(AL_INVALID_ENUM, alBufferi(buffers[0], AL_FREQUENCY, 3));
    LEAVES(AL_INVALID_ENUM, alBuffer3f(buffers[0], 1, 1, 1, 1));
    CHECK(alIsBuffer(0) && alIsBuffer(buffers[0]));
    LEAVES(AL_INVALID_VALUE, CHECK(!alIsBuffer(wrong)));
    LEAVES(AL_NO_ERROR, alGenBuffers(0, buffers));
    LEAVES(AL_INVALID_VALUE, alGenBuffers(-1, buffers));
    LEAVES(AL_INVALID_NAME, alDeleteBuffers(1, &wrong));
    LEAVES(AL_INVALID_VALUE, alDeleteBuffers(-1, buffers));
    LEAVES(AL_NO_ERROR, alDeleteBuffers(2, buffers));
    CHECK(!alIsBuffer(buffers[0]));
}

static void TestSources(void) {
    ALuint source, wrong = 99999;
    ALfloat number = -9, x = 0, y = 0, z = 0;
    ALint value = -9;
    LEAVES(AL_INVALID_VALUE, alGenSources(-1, &source));
    LEAVES(AL_NO_ERROR, alGenSources(1, &source));
    alGetSourcef(source, AL_MAX_DISTANCE, &number); CHECK(number == 1000);
    alGetSourcef(source, AL_CONE_INNER_ANGLE, &number); CHECK(number == 360);
    CHECK(integer(source, AL_SOURCE_STATE) == AL_INITIAL);
    CHECK(integer(source, AL_SOURCE_TYPE) == AL_UNDETERMINED);
    LEAVES(AL_INVALID_VALUE, alSourcef(source, AL_GAIN, -1));
    LEAVES(AL_INVALID_VALUE, alSourcef(source, AL_MAX_GAIN, 1.5));
    LEAVES(AL_INVALID_OPERATION, alSourcef(source, AL_LOOPING, 1));
    LEAVES(AL_INVALID_ENUM, alSourcei(source, AL_GAIN, 1));
    LEAVES(AL_INVALID_ENUM, alSourcei(source, AL_SOURCE_STATE, 1));
    LEAVES(AL_INVALID_VALUE, alSourcei(source, AL_BUFFER, 99999));
    LEAVES(AL_INVALID_ENUM, alGetSourcef(source, AL_LOOPING, &number));
    LEAVES(AL_INVALID_ENUM, alGetSourcei(source, AL_GAIN, &value));
    LEAVES(AL_NO_ERROR, alSource3f(source, AL_DIRECTION, 1, 2, 3));
    LEAVES(AL_NO_ERROR, alGetSource3f(source, AL_DIRECTION, &x, &y, &z));
    CHECK(x == 1 && y == 2 && z == 3);
    LEAVES(AL_INVALID_ENUM, alSource3f(source, AL_GAIN, 1, 2, 3));
    LEAVES(AL_INVALID_NAME, alSourcef(wrong, AL_GAIN, 1));
    CHECK(alIsSource(source));
    LEAVES(AL_INVALID_NAME, CHECK(!alIsSource(0)));
    LEAVES(AL_INVALID_NAME, alDeleteSources(1, &wrong));
    LEAVES(AL_NO_ERROR, alDeleteSources(1, &source));
    LEAVES(AL_INVALID_NAME, CHECK(!alIsSource(source)));
}

static void TestPlaying(void) {
    ALuint source, buffer;
    ALfloat seconds = 0;
    alGenSources(1, &source);
    alGenBuffers(1, &buffer);
    alBufferData(buffer, AL_FORMAT_MONO16, silence, 22050, 22050);
    LEAVES(AL_NO_ERROR, alSourcePlay(source));
    CHECK(integer(source, AL_SOURCE_STATE) == AL_INITIAL);
    LEAVES(AL_NO_ERROR, alSourcei(source, AL_BUFFER, buffer));
    CHECK(integer(source, AL_SOURCE_TYPE) == AL_STATIC);
    CHECK(integer(source, AL_BUFFER) == buffer);
    CHECK(integer(source, AL_BUFFERS_QUEUED) == 1);
    LEAVES(AL_INVALID_OPERATION, alSourceQueueBuffers(source, 1, &buffer));
    LEAVES(AL_NO_ERROR, alSourcePlay(source));
    CHECK(integer(source, AL_SOURCE_STATE) == AL_PLAYING);
    LEAVES(AL_INVALID_OPERATION, alSourcei(source, AL_BUFFER, 0));
    LEAVES(AL_INVALID_OPERATION, alDeleteBuffers(1, &buffer));
    usleep(200000);
    alSourcePause(source);
    CHECK(integer(source, AL_SOURCE_STATE) == AL_PAUSED);
    alGetSourcef(source, AL_SEC_OFFSET, &seconds);
    CHECK(seconds > 0 && seconds < 0.5);
    alSourcePlay(source);
    CHECK(waitFor(source, AL_SOURCE_STATE, AL_STOPPED));
    CHECK(integer(source, AL_BUFFERS_PROCESSED) == 1);
    alSourcePause(source);
    CHECK(integer(source, AL_SOURCE_STATE) == AL_STOPPED);
    alSourceRewind(source);
    CHECK(integer(source, AL_SOURCE_STATE) == AL_INITIAL);
    LEAVES(AL_NO_ERROR, alSourcei(source, AL_BUFFER, 0));
    CHECK(integer(source, AL_SOURCE_TYPE) == AL_UNDETERMINED);
    LEAVES(AL_NO_ERROR, alDeleteBuffers(1, &buffer));
    alDeleteSources(1, &source);
}

static void TestQueue(void) {
    ALuint source, buffers[3], taken = 0;
    alGenSources(1, &source);
    alGenBuffers(3, buffers);
    for (int index = 0; index < 3; index++) alBufferData(buffers[index], AL_FORMAT_MONO16, silence, 8820, 22050);
    LEAVES(AL_NO_ERROR, alSourceQueueBuffers(source, 3, buffers));
    CHECK(integer(source, AL_SOURCE_TYPE) == AL_STREAMING);
    CHECK(integer(source, AL_BUFFERS_QUEUED) == 3);
    CHECK(integer(source, AL_BUFFERS_PROCESSED) == 0);
    alSourcePlay(source);
    CHECK(waitFor(source, AL_BUFFERS_PROCESSED, 1));
    LEAVES(AL_NO_ERROR, alSourceUnqueueBuffers(source, 1, &taken));
    CHECK(taken == buffers[0]);
    CHECK(integer(source, AL_BUFFERS_QUEUED) == 2);
    LEAVES(AL_INVALID_VALUE, { ALuint many[3]; alSourceUnqueueBuffers(source, 3, many); });
    CHECK(waitFor(source, AL_SOURCE_STATE, AL_STOPPED));
    CHECK(integer(source, AL_BUFFERS_PROCESSED) == 2);
    alDeleteSources(1, &source);
    LEAVES(AL_NO_ERROR, alDeleteBuffers(3, buffers));
}

static void TestOffsets(void) {
    ALuint source, buffers[3];
    ALfloat seconds = 0;
    alGenSources(1, &source);
    alGenBuffers(3, buffers);
    for (int index = 0; index < 3; index++) alBufferData(buffers[index], AL_FORMAT_MONO16, silence, 8820, 22050);
    alSourceQueueBuffers(source, 3, buffers);
    LEAVES(AL_NO_ERROR, alSourcei(source, AL_BYTE_OFFSET, 9000));
    CHECK(integer(source, AL_SAMPLE_OFFSET) == 4500);
    alGetSourcef(source, AL_SEC_OFFSET, &seconds);
    CHECK(fabsf(seconds - 4500 / 22050.f) < 0.0001);
    LEAVES(AL_INVALID_VALUE, alSourcei(source, AL_BYTE_OFFSET, 30000));
    LEAVES(AL_INVALID_VALUE, alSourcei(source, AL_SAMPLE_OFFSET, -1));
    CHECK(integer(source, AL_SOURCE_STATE) == AL_INITIAL);
    alDeleteSources(1, &source);
}

static void TestExtensions(ALCdevice *device) {
    ALdouble (*rate)(void) = (ALdouble (*)(void))alcGetProcAddress(device, "alcMacOSXGetMixerOutputRate");
    ALint (*quality)(void) = (ALint (*)(void))alcGetProcAddress(device, "alcMacOSXGetRenderingQuality");
    ALint (*busses)(void) = (ALint (*)(void))alcGetProcAddress(device, "alcMacOSXGetMixerMaxiumumBusses");
    CHECK(rate && rate() > 0);
    CHECK(quality && quality() == 'rdlo');
    CHECK(busses && busses() == 64);
}

static void TestContexts(ALCdevice *device, ALCcontext *context) {
    ALCint attributes[] = {ALC_FREQUENCY, 22050, ALC_MONO_SOURCES, 10, 0}, values[8] = {0}, size = 0;
    ALuint source, buffer;
    alGenSources(1, &source);
    alGenBuffers(1, &buffer);
    alcGetIntegerv(device, ALC_MAJOR_VERSION, 1, values);
    alcGetIntegerv(device, ALC_MINOR_VERSION, 1, values + 1);
    CHECK(values[0] == 1 && values[1] == 1);
    ALCcontext *other = alcCreateContext(device, attributes);
    CHECK(other && alcMakeContextCurrent(other));
    CHECK(alcGetCurrentContext() == other);
    CHECK(alcGetContextsDevice(other) == device);
    alcGetIntegerv(device, ALC_ATTRIBUTES_SIZE, 1, &size);
    CHECK(size == 5);
    alcGetIntegerv(device, ALC_ALL_ATTRIBUTES, size, values);
    CHECK(memcmp(values, attributes, sizeof attributes) == 0);
    // Sources belong to a context, buffers to all.
    CHECK(!alIsSource(source));
    CHECK(alIsBuffer(buffer));
    alcMakeContextCurrent(context);
    alcDestroyContext(other);
    CHECK(alIsSource(source));
    alDeleteSources(1, &source);
    alDeleteBuffers(1, &buffer);
}

static void TestWaveFile(void) {
    unsigned char file[48] = "RIFF\x28\0\0\0WAVEfmt \x10\0\0\0\1\0\2\0\x22\x56\0\0\x88\x58\1\0\4\0\x10\0data\4\0\0\0\1\2\3\4";
    ALenum format = 0;
    ALvoid *data = NULL;
    ALsizei size = 0, rate = 0;
    NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString];
    [[NSData dataWithBytes:file length:sizeof file] writeToFile:path atomically:NO];
    alutLoadWAVFile((ALbyte *)path.fileSystemRepresentation, &format, &data, &size, &rate);
    [NSFileManager.defaultManager removeItemAtPath:path error:NULL];
    CHECK(format == AL_FORMAT_STEREO16);
    CHECK(size == 4);
    CHECK(rate == 22050);
    CHECK(data && memcmp(data, "\1\2\3\4", 4) == 0);
    alutUnloadWAV(format, data, size, rate);
    // The file is gone now: nothing is written.
    size = 77;
    data = NULL;
    alutLoadWAVFile((ALbyte *)path.fileSystemRepresentation, &format, &data, &size, &rate);
    CHECK(data == NULL && size == 77);
#ifndef SYSTEM
    // The system's crashes, whatever it is given.
    alutLoadWAVMemory((ALbyte *)file, &format, &data, &size, &rate);
    CHECK(format == AL_FORMAT_STEREO16 && size == 4 && rate == 22050);
    CHECK(data && memcmp(data, "\1\2\3\4", 4) == 0);
    alutUnloadWAV(format, data, size, rate);
#endif
}

#ifndef SYSTEM
static int notices;
static ALvoid noticed(ALuint source, ALuint event, ALvoid *data) { if (data == &notices) __atomic_add_fetch(&notices, 1, __ATOMIC_SEQ_CST); }

/// What is this library's own: the system answers differently, or can't be asked without a microphone.
static void TestOurs(ALCdevice *device) {
    ALCint value = 0;
    alcGetError(device);
    CHECK(!alcMakeContextCurrent((ALCcontext *)99999));
    CHECK(alcGetError(device) == ALC_INVALID_CONTEXT);
    CHECK(!alcCloseDevice((ALCdevice *)99999));
    CHECK(alcGetError(device) == ALC_INVALID_DEVICE);
    alcGetIntegerv(device, ALC_FREQUENCY, 1, &value);
    CHECK(value == 44100);
    alcGetIntegerv(device, 0x999, 1, &value);
    CHECK(alcGetError(device) == ALC_INVALID_ENUM);
    CHECK(alcCaptureOpenDevice(NULL, 44100, AL_FORMAT_MONO16, 1024) == NULL);
    CHECK(alcGetError(device) == ALC_INVALID_VALUE);
    CHECK(!alcIsExtensionPresent(device, "ALC_EXT_CAPTURE"));

    typedef ALenum (*Add)(ALuint, ALuint, ALvoid (*)(ALuint, ALuint, ALvoid *), ALvoid *);
    Add add = (Add)alGetProcAddress("alSourceAddNotification");
    ALuint source, buffer;
    alGenSources(1, &source);
    alGenBuffers(1, &buffer);
    alBufferData(buffer, AL_FORMAT_MONO16, silence, 4410, 22050);
    alSourcei(source, AL_BUFFER, buffer);
    CHECK(add(source, AL_SOURCE_STATE, noticed, &notices) == AL_NO_ERROR);
    CHECK(add(99999, AL_SOURCE_STATE, noticed, &notices) == AL_INVALID_NAME);
    alSourcePlay(source);
    CHECK(waitFor(source, AL_SOURCE_STATE, AL_STOPPED));
    for (int turn = 0; turn < 100 && __atomic_load_n(&notices, __ATOMIC_SEQ_CST) < 2; turn++) usleep(10000);
    // The start, and the end.
    CHECK(__atomic_load_n(&notices, __ATOMIC_SEQ_CST) == 2);
    alDeleteSources(1, &source);
    alDeleteBuffers(1, &buffer);
}

static void TestUtility(void) {
    alutInit(NULL, NULL);
    CHECK(alcGetCurrentContext() != NULL);
    alutExit();
    CHECK(alcGetCurrentContext() == NULL);
}
#endif

int main(void) {
    @autoreleasepool {
        TestWithoutContext();
        ALCdevice *device = alcOpenDevice(NULL);
        ALCcontext *context = alcCreateContext(device, NULL);
        CHECK(device && context && alcMakeContextCurrent(context));
        alListenerf(AL_GAIN, 0);
        TestNames(device);
        TestState();
        TestListener();
        TestBuffers();
        TestSources();
        TestPlaying();
        TestQueue();
        TestOffsets();
        TestExtensions(device);
        TestContexts(device, context);
        TestWaveFile();
#ifndef SYSTEM
        TestOurs(device);
#endif
        alcMakeContextCurrent(NULL);
        alcDestroyContext(context);
        CHECK(alcCloseDevice(device));
#ifndef SYSTEM
        TestUtility();
#endif
        printf("%d checks, %d failures\n", checks, failures);
    }
    return failures != 0;
}
