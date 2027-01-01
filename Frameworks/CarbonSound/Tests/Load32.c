// Opens the 32-bit Linux CarbonSound as a loader would, by its path, and
// calls the Sound Manager with no sound device attached, which is how it is
// until a host gives one: channels can't be made, and the calls that need
// none answer.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

typedef int16_t OSErr;
typedef unsigned char Boolean;
typedef char **Handle;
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

int main(int argc, char **argv) {
    if (argc < 2) return 2;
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

    if (failures) return 1;
    printf("the Sound Manager loads and answers\n");
    return 0;
}
