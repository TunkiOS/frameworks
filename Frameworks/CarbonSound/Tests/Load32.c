// Opens the 32-bit Linux CarbonSound as a loader would, by its path, and
// calls the Sound Manager with no sound device attached, which is how it is
// until a host gives one: channels can't be made, and the calls that need
// none answer.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

typedef int16_t OSErr;
typedef unsigned char Boolean;
typedef char **Handle;
typedef struct { int16_t v, h; } Point;
#pragma pack(push, 2)
typedef struct { uint16_t cmd; int16_t param1; int32_t param2; } SndCommand;
typedef struct {
    void *nextChan, *firstMod, *callBack;
    long userInfo, wait;
    SndCommand cmdInProgress;
    int16_t flags, qLength, qHead, qTail;
    SndCommand queue[128];
} SndChannel;
typedef struct { int16_t smMaxCPULoad, smNumChannels, smCurCPULoad; } SMStatus;
typedef struct {
    uint32_t scStartTime, scEndTime, scCurrentTime;
    Boolean scChannelBusy, scChannelDisposed, scChannelPaused, scUnused;
    uint32_t scChannelAttributes;
    int32_t scCPULoad;
} SCStatus;
#pragma pack(pop)

static int failures = 0;
static void *library;

static void check(int passed, const char *what) {
    if (passed) return;
    printf("FAIL %s\n", what);
    failures++;
}

static void *find(const char *name) {
    void *found = dlsym(library, name);
    if (found == NULL) {
        printf("FAIL %s: not found\n", name);
        failures++;
    }
    return found;
}

static int called;
static void callBack(SndChannel *chan, SndCommand *cmd) { called += chan->userInfo == 5 && cmd->cmd == 13 && cmd->param2 == 9; }

// A format 1 'snd ' resource: the sampled synthesizer, one bufferCmd whose
// sound is at 20, and a standard header of three samples at 22,050 Hz.
static const uint8_t sound[] = {
    0, 1, 0, 1, 0, 5, 0, 0, 0, 0x80, 0, 1, 0x80, 0x51, 0, 0, 0, 0, 0, 20,
    0, 0, 0, 0, 0, 0, 0, 3, 0x56, 0x22, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 60, 128, 255, 0,
};

static int interrupted, completed;
static void interruptRoutine(void *block, char *data, short peak, long sampleSize) {
    interrupted += block == &interrupted && data == (char *)&completed && peak == 77 && sampleSize == 16;
}
static void completionRoutine(void *block) { completed += block == &completed; }

// The Sound Input Manager of a machine with no sound input.
static void soundInput(void) {
    uint32_t (*version)(void) = find("SPBVersion");
    OSErr (*indexedDevice)(short, unsigned char *, Handle *) = find("SPBGetIndexedDevice");
    OSErr (*openDevice)(const unsigned char *, short, long *) = find("SPBOpenDevice");
    OSErr (*closeDevice)(long) = find("SPBCloseDevice");
    OSErr (*signIn)(short, const unsigned char *) = find("SPBSignInDevice"), (*signOut)(short) = find("SPBSignOutDevice");
    OSErr (*record)(void *, Boolean) = find("SPBRecord");
    OSErr (*pauseRecording)(long) = find("SPBPauseRecording"), (*resumeRecording)(long) = find("SPBResumeRecording");
    OSErr (*stopRecording)(long) = find("SPBStopRecording");
    OSErr (*recordingStatus)(long, short *, short *, unsigned long *, unsigned long *, unsigned long *, unsigned long *)
        = find("SPBGetRecordingStatus");
    OSErr (*getInfo)(long, uint32_t, void *) = find("SPBGetDeviceInfo"), (*setInfo)(long, uint32_t, void *) = find("SPBSetDeviceInfo");
    OSErr (*toBytes)(long, long *) = find("SPBMillisecondsToBytes"), (*toMilliseconds)(long, long *) = find("SPBBytesToMilliseconds");
    OSErr (*sndRecord)(void *, Point, uint32_t, Handle *) = find("SndRecord");
    if (failures) return;

    check(version() == 0x03098000, "SPBVersion");
    // No devices: the list ends at its first index.
    unsigned char name[256] = { 3, 'a', 'b', 'c' };
    Handle icon = (Handle)&name;
    check(indexedDevice(1, name, &icon) == -221 && name[0] == 3 && icon == (Handle)&name && indexedDevice(0, NULL, NULL) == -221,
          "SPBGetIndexedDevice");
    long reference = 7;
    check(openDevice(name, 1, &reference) == -228 && reference == 7, "SPBOpenDevice by name");
    check(openDevice((const unsigned char *)"", 1, &reference) == -220 && openDevice(NULL, 0, &reference) == -220 && reference == 7,
          "SPBOpenDevice of the default device");
    check(openDevice(name, 1, NULL) == -50, "SPBOpenDevice with nowhere to put the reference");
    check(closeDevice(7) == -229 && closeDevice(0) == -229, "SPBCloseDevice");
    check(signIn(-40, name) == -221 && signOut(-40) == -221, "SPBSignInDevice");

    // No reference number is a device's.
    uint8_t block[38];
    memset(block, 0x55, sizeof block);
    short status = 9, meter = 9;
    unsigned long samples = 9;
    long value = 500;
    check(record(block, 0) == -221 && record(block, 1) == -221 && block[0] == 0x55 && block[32] == 0x55 && record(NULL, 0) == -50,
          "SPBRecord");
    check(pauseRecording(7) == -221 && resumeRecording(7) == -221 && stopRecording(7) == -221, "SPBPauseRecording");
    check(recordingStatus(7, &status, &meter, &samples, &samples, &samples, &samples) == -221 && status == 9 && meter == 9 && samples == 9
          && recordingStatus(7, NULL, NULL, NULL, NULL, NULL, NULL) == -221, "SPBGetRecordingStatus");
    check(getInfo(7, 'name', name) == -221 && setInfo(7, 'srat', &value) == -221 && name[0] == 3, "SPBGetDeviceInfo");
    check(toBytes(7, &value) == -221 && toMilliseconds(7, &value) == -221 && value == 500, "SPBMillisecondsToBytes");
    Point corner = { 50, 50 };
    Handle recorded = (Handle)&name;
    check(sndRecord(NULL, corner, 'good', &recorded) == -221 && recorded == (Handle)&name, "SndRecord");

    // Universal procedure pointers, each of which is its procedure.
    void *(*newInterrupt)(void *) = find("NewSIInterruptUPP"), *(*newCompletion)(void *) = find("NewSICompletionUPP");
    void (*disposeInterrupt)(void *) = find("DisposeSIInterruptUPP"), (*disposeCompletion)(void *) = find("DisposeSICompletionUPP");
    void (*invokeInterrupt)(void *, char *, short, long, void *) = find("InvokeSIInterruptUPP");
    void (*invokeCompletion)(void *, void *) = find("InvokeSICompletionUPP");
    if (failures) return;
    void *interruptUPP = newInterrupt(interruptRoutine), *completionUPP = newCompletion(completionRoutine);
    check(interruptUPP == (void *)interruptRoutine && completionUPP == (void *)completionRoutine, "NewSIInterruptUPP");
    invokeInterrupt(&interrupted, (char *)&completed, 77, 16, interruptUPP);
    invokeInterrupt(&interrupted, (char *)&completed, 77, 16, NULL);
    invokeCompletion(&completed, completionUPP);
    invokeCompletion(&completed, NULL);
    check(interrupted == 1 && completed == 1, "InvokeSIInterruptUPP and InvokeSICompletionUPP");
    disposeInterrupt(interruptUPP);
    disposeCompletion(completionUPP);
}

typedef struct { uint8_t hidden[80]; } FileRef;
typedef struct __attribute__((packed)) { int16_t volume; int32_t folder; unsigned char name[64]; } FileSpec;

// The headers of sounds to be recorded: a 'snd ' resource's in a handle, and an AIFF file's in a file.
static void soundHeaders(void) {
    Handle (*newHandle)(long) = find("NewHandle");
    void (*disposeHandle)(Handle) = find("DisposeHandle");
    OSErr (*headerOffset)(Handle, long *) = find("GetSoundHeaderOffset");
    OSErr (*setupSnd)(Handle, short, uint32_t, short, uint32_t, short, unsigned long, short *) = find("SetupSndHeader");
    OSErr (*setupAIFF)(short, short, uint32_t, short, uint32_t, unsigned long, unsigned long) = find("SetupAIFFHeader");
    int32_t (*fromPath)(const char *, FileRef *, unsigned char *) = find("FSPathMakeRef");
    OSErr (*getInfo)(const FileRef *, uint32_t, void *, void *, FileSpec *, FileRef *) = find("FSGetCatalogInfo");
    OSErr (*openFile)(const FileSpec *, signed char, short *) = find("FSpOpenDF");
    OSErr (*closeFile)(short) = find("FSClose");
    OSErr (*getPosition)(short, long *) = find("GetFPos"), (*setPosition)(short, short, long) = find("SetFPos");
    if (failures) return;

    Handle handle = newHandle(100), small = newHandle(10);
    check(handle != NULL && small != NULL, "NewHandle for headers");
    if (failures) return;
    const uint8_t *bytes = (const uint8_t *)*handle;
    short length = 0;
    long offset = 0;

    // Mono 8-bit sound with no compression: a standard header, 22 bytes after the resource's 20.
    memset(*handle, 0x55, 100);
    check(setupSnd(handle, 1, 0x56220000, 8, 'NONE', 60, 3, &length) == 0 && length == 42, "SetupSndHeader, a standard header");
    bytes = (const uint8_t *)*handle;
    check(headerOffset(handle, &offset) == 0 && offset == 20, "GetSoundHeaderOffset of what SetupSndHeader made");
    check(memcmp(bytes, "\0\1\0\1\0\5", 6) == 0 && memcmp(bytes + 24, "\0\0\0\3\x56\x22\0\0", 8) == 0 && bytes[40] == 0x00 && bytes[41] == 60
          && bytes[42] == 0x55, "the standard header's fields");

    // Other uncompressed sound: an extended header, whose frames are worked out from the bytes.
    check(setupSnd(handle, 2, 0xAC440000, 16, 'NONE', 60, 8, &length) == 0 && length == 84, "SetupSndHeader, an extended header");
    bytes = (const uint8_t *)*handle;
    check(memcmp(bytes + 24, "\0\0\0\2", 4) == 0 && bytes[40] == 0xFF && memcmp(bytes + 42, "\0\0\0\2", 4) == 0
          && memcmp(bytes + 68, "\0\x10", 2) == 0 && bytes[84] == 0x55, "the extended header's fields");

    // A compression type: a compressed header, whose packets are worked out from the bytes.
    check(setupSnd(handle, 1, 0x56220000, 16, 'ima4', 60, 68, &length) == 0 && length == 84, "SetupSndHeader, a compressed header");
    bytes = (const uint8_t *)*handle;
    check(bytes[40] == 0xFE && memcmp(bytes + 42, "\0\0\0\2", 4) == 0 && memcmp(bytes + 60, "ima4", 4) == 0, "the compressed header's fields");

    length = 9;
    check(setupSnd(handle, 1, 0x56220000, 16, 'zzzz', 60, 0, &length) == -223 && setupSnd(handle, 1, 0x56220000, 16, 'twos', 60, 0, &length) == -223
          && length == 9, "SetupSndHeader with a compression that isn't one");
    check(setupSnd(small, 1, 0x56220000, 8, 'NONE', 60, 0, &length) == -50 && setupSnd(NULL, 1, 0x56220000, 8, 'NONE', 60, 0, &length) == -50
          && setupSnd(handle, 1, 0x56220000, 8, 'NONE', 60, 0, NULL) == -50 && setupSnd(handle, 0, 0x56220000, 8, 'NONE', 60, 0, &length) == -50
          && length == 9, "SetupSndHeader with a handle too small, or none");
    disposeHandle(handle);
    disposeHandle(small);

    // An AIFF file's start, at the file's position, which is left after it.
    char folder[] = "/dev/shm/Sound32.XXXXXX", path[64];
    FileRef file;
    FileSpec spec = { 0 };
    short reference = 0;
    long position = -1;
    uint8_t written[80] = { 0 };
    check(mkdtemp(folder) != NULL, "a folder for the sound file");
    snprintf(path, sizeof path, "%s/Sound.aiff", folder);
    FILE *stream = fopen(path, "wb");
    check(stream != NULL && fclose(stream) == 0, "a sound file");
    check(fromPath(path, &file, NULL) == 0 && getInfo(&file, 0, NULL, NULL, &spec, NULL) == 0 && openFile(&spec, 3, &reference) == 0,
          "the sound file, open for writing");
    if (failures) return;
    check(setupAIFF(reference, 2, 0xAC440000, 16, 'NONE', 8, 0) == 0 && getPosition(reference, &position) == 0 && position == 54,
          "SetupAIFFHeader, an AIFF file");
    check(setupAIFF(reference, 2, 0xAC440000, 16, 'zzzz', 8, 0) == -223 && setupAIFF(reference, 0, 0xAC440000, 16, 'NONE', 8, 0) == -50
          && getPosition(reference, &position) == 0 && position == 54, "SetupAIFFHeader with a compression that isn't one");
    stream = fopen(path, "rb");
    check(stream != NULL && fread(written, 1, sizeof written, stream) == 54 && fclose(stream) == 0, "the AIFF file's header");
    // The form counts the 8 bytes of samples to come; 2 frames of 2 channels of 16 bits.
    check(memcmp(written, "FORM\0\0\0\x36" "AIFFCOMM\0\0\0\x12\0\2\0\0\0\2\0\x10", 28) == 0
          && memcmp(written + 38, "SSND\0\0\0\x10\0\0\0\0\0\0\0\0", 16) == 0, "the AIFF header's chunks");

    // A compression type makes an AIFF-C file; the frames given are the ones written.
    check(setPosition(reference, 1, 0) == 0 && setupAIFF(reference, 1, 0x56220000, 16, 'ima4', 68, 128) == 0
          && getPosition(reference, &position) == 0 && position == 72, "SetupAIFFHeader, an AIFF-C file");
    check(closeFile(reference) == 0, "FSClose");
    stream = fopen(path, "rb");
    check(stream != NULL && fread(written, 1, sizeof written, stream) == 72 && fclose(stream) == 0, "the AIFF-C file's header");
    check(memcmp(written + 8, "AIFCFVER\0\0\0\4\xA2\x80\x51\x40" "COMM\0\0\0\x18\0\1\0\0\0\x80\0\x10", 32) == 0
          && memcmp(written + 50, "ima4\0\0SSND", 10) == 0, "the AIFF-C header's chunks");
    check(setupAIFF(reference, 1, 0x56220000, 16, 'NONE', 0, 0) != 0, "SetupAIFFHeader on a file that is closed");
    remove(path);
    rmdir(folder);
}

// A sound component's settings, kept in a resource file in the Preferences folder and read back.
static void soundPreferences(void) {
    Handle (*newHandle)(long) = find("NewHandle");
    void (*disposeHandle)(Handle) = find("DisposeHandle");
    long (*handleSize)(Handle) = find("GetHandleSize");
    short (*currentFile)(void) = find("CurResFile");
    OSErr (*setPreference)(uint32_t, const unsigned char *, Handle) = find("SetSoundPreference");
    OSErr (*getPreference)(uint32_t, const unsigned char *, Handle) = find("GetSoundPreference");
    if (failures) return;

    const unsigned char *name = (const unsigned char *)"\6Output", *other = (const unsigned char *)"\5Input";
    Handle settings = newHandle(6), read = newHandle(2);
    memcpy(*settings, "abcdef", 6);
    memcpy(*read, "zz", 2);
    short file = currentFile();
    check(getPreference('Test', name, read) == -192 && handleSize(read) == 2 && !memcmp(*read, "zz", 2), "GetSoundPreference with nothing kept");
    check(setPreference('Test', name, settings) == 0 && handleSize(settings) == 6 && currentFile() == file, "SetSoundPreference");
    check(getPreference('Test', name, read) == 0 && handleSize(read) == 6 && !memcmp(*read, "abcdef", 6) && currentFile() == file,
          "GetSoundPreference");
    check(getPreference('Test', other, read) == -192 && getPreference('Tes2', name, read) == -192 && handleSize(read) == 6,
          "GetSoundPreference by another name or type");
    // What is kept under a type and name is replaced, and another name is kept beside it.
    memcpy(*settings, "xyz", 3);
    Handle shorter = newHandle(3);
    memcpy(*shorter, "xyz", 3);
    check(setPreference('Test', name, shorter) == 0 && setPreference('Test', other, settings) == 0, "SetSoundPreference again");
    check(getPreference('Test', name, read) == 0 && handleSize(read) == 3 && !memcmp(*read, "xyz", 3), "a preference replaced");
    check(getPreference('Test', other, read) == 0 && handleSize(read) == 6 && !memcmp(*read, "xyzdef", 6), "a second preference");
    check(setPreference('Test', NULL, settings) == -50 && setPreference('Test', name, NULL) == -50 && getPreference('Test', name, NULL) == -50
          && getPreference('Test', NULL, read) == -50, "the preferences with nothing to keep");
    disposeHandle(settings);
    disposeHandle(shorter);
    disposeHandle(read);
}

// The calls to sound components, of which there are none.
static void soundComponents(void) {
    OSErr (*openMixer)(void *, long, void **) = find("OpenMixerSoundComponent"), (*closeMixer)(void *) = find("CloseMixerSoundComponent");
    long (*initOutput)(void *, long) = find("SoundComponentInitOutputDevice");
    long (*setSource)(void *, void *, void *) = find("SoundComponentSetSource"), (*getSource)(void *, void *, void **) = find("SoundComponentGetSource");
    long (*getSourceData)(void *, void **) = find("SoundComponentGetSourceData"), (*setOutput)(void *, void *, void **) = find("SoundComponentSetOutput");
    long (*addSource)(void *, void **) = find("SoundComponentAddSource"), (*removeSource)(void *, void *) = find("SoundComponentRemoveSource");
    long (*getInfo)(void *, void *, uint32_t, void *) = find("SoundComponentGetInfo"), (*setInfo)(void *, void *, uint32_t, void *) = find("SoundComponentSetInfo");
    long (*startSource)(void *, short, void **) = find("SoundComponentStartSource"), (*stopSource)(void *, short, void **) = find("SoundComponentStopSource");
    long (*pauseSource)(void *, short, void **) = find("SoundComponentPauseSource");
    long (*playBuffer)(void *, void *, void *, long) = find("SoundComponentPlaySourceBuffer");
    if (failures) return;

    const long badInstance = (long)(int32_t)0x80008001;
    long thing = 7;
    void *given = &thing, *sources[1] = { &thing };
    check(openMixer(&thing, 0, &given) == -3000 && given == NULL && openMixer(&thing, 0, NULL) == -3000 && closeMixer(&thing) == -3000
          && closeMixer(NULL) == -3000, "OpenMixerSoundComponent, CloseMixerSoundComponent");
    check(initOutput(&thing, 0) == badInstance && setSource(&thing, &thing, &thing) == badInstance && removeSource(&thing, &thing) == badInstance,
          "SoundComponentInitOutputDevice and the like");
    given = &thing;
    check(getSource(&thing, &thing, &given) == badInstance && given == NULL, "SoundComponentGetSource");
    given = &thing;
    check(getSourceData(&thing, &given) == badInstance && given == NULL, "SoundComponentGetSourceData");
    given = &thing;
    check(setOutput(&thing, &thing, &given) == badInstance && given == NULL, "SoundComponentSetOutput");
    given = &thing;
    check(addSource(&thing, &given) == badInstance && given == NULL && addSource(NULL, NULL) == badInstance, "SoundComponentAddSource");
    check(getInfo(&thing, &thing, 'srat', &thing) == badInstance && thing == 7 && setInfo(&thing, &thing, 'srat', &thing) == badInstance,
          "SoundComponentGetInfo, SoundComponentSetInfo");
    check(startSource(&thing, 1, sources) == badInstance && stopSource(&thing, 1, sources) == badInstance
          && pauseSource(&thing, 1, sources) == badInstance && playBuffer(&thing, &thing, &thing, 0) == badInstance, "a component's sources");
}

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    // The Preferences folder is in the home folder: a new one, so that nothing of the user's is touched.
    char home[] = "/tmp/CarbonSoundLoad32.XXXXXX";
    if (mkdtemp(home) == NULL || setenv("HOME", home, 1) != 0) return 2;
    library = dlopen(argv[1], RTLD_NOW);
    if (library == NULL) {
        printf("FAIL dlopen: %s\n", dlerror());
        return 1;
    }
    check(sizeof(SndChannel) == 1060 && sizeof(SndCommand) == 8 && sizeof(SCStatus) == 24 && sizeof(SMStatus) == 6, "the records' sizes");

    // CarbonCore's handles, which the library links.
    Handle (*newHandle)(long) = find("NewHandle");
    void (*disposeHandle)(Handle) = find("DisposeHandle");

    OSErr (*newChannel)(SndChannel **, short, long, void *) = find("SndNewChannel");
    OSErr (*disposeChannel)(SndChannel *, Boolean) = find("SndDisposeChannel");
    OSErr (*doCommand)(SndChannel *, const SndCommand *, Boolean) = find("SndDoCommand");
    OSErr (*doImmediate)(SndChannel *, const SndCommand *) = find("SndDoImmediate");
    OSErr (*play)(SndChannel *, Handle, Boolean) = find("SndPlay");
    OSErr (*channelStatus)(SndChannel *, short, SCStatus *) = find("SndChannelStatus");
    OSErr (*managerStatus)(short, SMStatus *) = find("SndManagerStatus");
    uint32_t (*version)(void) = find("SndSoundManagerVersion");
    OSErr (*headerOffset)(Handle, long *) = find("GetSoundHeaderOffset");
    if (failures) return 1;

    // No device: notEnoughHardwareErr, with no record made and the program's left alone.
    SndChannel *made = NULL;
    check(newChannel(&made, 5, 0, NULL) == -201 && made == NULL, "SndNewChannel with no device, a record to make");
    SndChannel record, *given = &record;
    memset(&record, 0, sizeof record);
    record.userInfo = 5;
    record.qLength = 16;
    check(newChannel(&given, 0, 0, callBack) == -201 && given == &record && record.callBack == NULL && record.qLength == 16,
          "SndNewChannel with no device, the program's record");
    check(newChannel(NULL, 5, 0, NULL) == -205, "SndNewChannel with nowhere to put the channel");
    check(newChannel(&given, 2, 0, NULL) == -50, "SndNewChannel with a synth that isn't one");

    // A record that is no channel's.
    SndCommand quiet = { 3, 0, 0 };
    SCStatus status;
    memset(&status, 0x55, sizeof status);
    check(disposeChannel(&record, 1) == -205 && disposeChannel(NULL, 1) == -205, "SndDisposeChannel of no channel");
    check(doCommand(&record, &quiet, 0) == -205 && doImmediate(&record, &quiet) == -205 && doCommand(NULL, &quiet, 1) == -205,
          "SndDoCommand to no channel");
    check(channelStatus(&record, sizeof status, &status) == -205 && status.scChannelBusy == 0x55, "SndChannelStatus of no channel");

    SMStatus manager = { 9, 9, 9 };
    check(managerStatus(sizeof manager, &manager) == 0 && manager.smMaxCPULoad == 100 && manager.smNumChannels == 0
          && manager.smCurCPULoad == 0, "SndManagerStatus");
    manager.smNumChannels = 9;
    check(managerStatus(2, &manager) == 0 && manager.smNumChannels == 9 && managerStatus(6, NULL) == -50, "SndManagerStatus with a short record");
    check(version() == 0x03098000, "SndSoundManagerVersion");

    // 'snd ' resources in handles.
    Handle resource = newHandle(sizeof sound), other = newHandle(8);
    check(resource != NULL && other != NULL, "NewHandle");
    if (failures) return 1;
    memcpy(*resource, sound, sizeof sound);
    memset(*other, 0, 8);
    long offset = -1;
    check(headerOffset(resource, &offset) == 0 && offset == 20, "GetSoundHeaderOffset");
    check(headerOffset(other, &offset) == -206 && headerOffset(NULL, &offset) == -50 && headerOffset(resource, NULL) == -50,
          "GetSoundHeaderOffset of what isn't a sound");
    check(play(NULL, resource, 0) == -201, "SndPlay with no device");
    check(play(&record, resource, 1) == -205, "SndPlay on no channel");
    check(play(NULL, other, 0) == -206 && play(NULL, NULL, 0) == -204, "SndPlay of what isn't a sound");
    disposeHandle(resource);
    disposeHandle(other);

    // The alert sound and the volumes.
    void (*sysBeep)(short) = find("SysBeep");
    void (*getBeepState)(short *) = find("SndGetSysBeepState");
    OSErr (*setBeepState)(short) = find("SndSetSysBeepState");
    OSErr (*getBeepVolume)(long *) = find("GetSysBeepVolume"), (*setBeepVolume)(long) = find("SetSysBeepVolume");
    OSErr (*getOutputVolume)(long *) = find("GetDefaultOutputVolume"), (*setOutputVolume)(long) = find("SetDefaultOutputVolume");
    if (failures) return 1;
    short state = 9;
    long level = 0;
    sysBeep(30);
    getBeepState(&state);
    check(state == 1, "SndGetSysBeepState to begin with");
    check(setBeepState(0) == 0 && (getBeepState(&state), state == 0) && setBeepState(2) == -50 && (getBeepState(&state), state == 0),
          "SndSetSysBeepState");
    check(setBeepState(1) == 0 && (getBeepState(&state), state == 1), "SndSetSysBeepState back");
    getBeepState(NULL);
    check(getBeepVolume(&level) == 0 && level == 0x01000100 && getOutputVolume(&level) == 0 && level == 0x01000100, "the volumes to begin with");
    check(setBeepVolume(0x00800040) == 0 && getBeepVolume(&level) == 0 && level == 0x00800040, "SetSysBeepVolume");
    check(setOutputVolume(0x00400080) == 0 && getOutputVolume(&level) == 0 && level == 0x00400080, "SetDefaultOutputVolume");
    check(getBeepVolume(&level) == 0 && level == 0x00800040, "the alert sound's volume is its own");
    check(getBeepVolume(NULL) == -50 && getOutputVolume(NULL) == -50, "the volumes with nowhere to put them");
    setOutputVolume(0x01000100);
    setBeepVolume(0x01000100);

    // Universal procedure pointers, each of which is its procedure.
    void *(*newUPP)(void *) = find("NewSndCallBackUPP");
    void (*disposeUPP)(void *) = find("DisposeSndCallBackUPP");
    void (*invokeUPP)(SndChannel *, SndCommand *, void *) = find("InvokeSndCallBackUPP");
    if (failures) return 1;
    SndCommand callBackCommand = { 13, 0, 9 };
    void *upp = newUPP(callBack);
    check(upp == (void *)callBack, "NewSndCallBackUPP");
    invokeUPP(&record, &callBackCommand, upp);
    invokeUPP(&record, &callBackCommand, NULL);
    check(called == 1, "InvokeSndCallBackUPP");
    disposeUPP(upp);

    // Rounded to the nearest, held at the largest, and the largest for a divisor of 0.
    uint32_t (*mulDiv)(uint32_t, uint32_t, uint32_t) = find("UnsignedFixedMulDiv");
    if (failures) return 1;
    check(mulDiv(0x00020000, 0x00030000, 0x00010000) == 0x00060000 && mulDiv(0xAC440000, 0x00010000, 0x00020000) == 0x56220000,
          "UnsignedFixedMulDiv");
    check(mulDiv(3, 1, 2) == 2 && mulDiv(1, 1, 3) == 0 && mulDiv(2, 1, 3) == 1, "UnsignedFixedMulDiv rounds to the nearest");
    check(mulDiv(0xFFFFFFFF, 0xFFFFFFFF, 1) == 0xFFFFFFFF && mulDiv(5, 5, 0) == 0xFFFFFFFF && mulDiv(0, 5, 7) == 0,
          "UnsignedFixedMulDiv at its ends");

    soundInput();
    soundHeaders();
    soundPreferences();
    soundComponents();

    if (failures) return 1;
    printf("the Sound Manager loads and answers\n");
    return 0;
}
