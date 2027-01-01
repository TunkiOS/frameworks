// Opens the 32-bit Linux OSServices as a loader would, by its path, and asks
// the Power Manager what a machine with no battery, modem or sleep of its own
// answers.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

typedef int16_t OSErr;
typedef unsigned char Boolean;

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

static long slept;
static long sleepProcedure(long message, void *record) {
    slept += message;
    return record == &slept ? 7 : 0;
}

static int spun;
static void spindownProcedure(void *element) { spun += element == &spun; }

static long changed;
static void stateProcedure(void *element, long bits) { changed += element == &changed ? bits : 0; }

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    library = dlopen(argv[1], RTLD_NOW);
    if (library == NULL) {
        printf("FAIL dlopen: %s\n", dlerror());
        return 1;
    }

    // The processor: the host's speed where it says, and no control over it.
    long (*cpuSpeed)(void) = find("GetCPUSpeed");
    short (*current)(void) = find("CurrentProcessorSpeed"), (*maximum)(void) = find("MaximumProcessorSpeed");
    short (*minimum)(void) = find("MinimumProcessorSpeed");
    Boolean (*fullSpeed)(void) = find("FullProcessorSpeed"), (*setSpeed)(Boolean) = find("SetProcessorSpeed");
    Boolean (*cycling)(void) = find("IsProcessorCyclingEnabled");
    void (*enableCycling)(Boolean) = find("EnableProcessorCycling");
    if (failures) return 1;
    check(cpuSpeed() >= 0 && minimum() >= 0 && minimum() <= current() && current() <= maximum(), "the processor's speeds");
    check(current() == cpuSpeed() || cpuSpeed() > 32767, "CurrentProcessorSpeed is GetCPUSpeed");
    enableCycling(1);
    check(fullSpeed() == 0 && setSpeed(1) == 0 && cycling() == 0, "no control over the processor's speed");

    // No batteries.
    short (*batteries)(void) = find("BatteryCount");
    void (*scaledInfo)(short, void *) = find("GetScaledBatteryInfo");
    int32_t (*voltage)(short) = find("GetBatteryVoltage");
    void (*times)(short, void *) = find("GetBatteryTimes");
    OSErr (*batteryStatus)(uint8_t *, uint8_t *) = find("BatteryStatus");
    if (failures) return 1;
    uint8_t info[6], timeRecord[18], status = 9, power = 9;
    memset(info, 0x55, sizeof info);
    memset(timeRecord, 0x55, sizeof timeRecord);
    scaledInfo(1, info);
    times(1, timeRecord);
    scaledInfo(1, NULL);
    times(1, NULL);
    check(batteries() == 0 && voltage(1) == 0, "BatteryCount");
    check(memcmp(info, "\0\0\0\0\x55\x55", 6) == 0, "GetScaledBatteryInfo: four bytes of zeros");
    check(memcmp(timeRecord, "\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\x55\x55", 18) == 0, "GetBatteryTimes: sixteen bytes of zeros");
    check(batteryStatus(&status, &power) == -4 && status == 0 && power == 0 && batteryStatus(NULL, NULL) == -4, "BatteryStatus");

    // Sleep, idling and activity.
    OSErr (*activity)(uint8_t) = find("UpdateSystemActivity"), (*delayIdle)(void) = find("DelaySystemIdle");
    OSErr (*lastActivity)(void *) = find("GetLastActivity");
    long (*idleUpdate)(void) = find("IdleUpdate");
    void (*enableIdle)(void) = find("EnableIdle"), (*disableIdle)(void) = find("DisableIdle");
    void (*sleepInstall)(void *) = find("SleepQInstall"), (*sleepRemove)(void *) = find("SleepQRemove");
    void (*autoSleep)(Boolean) = find("AutoSleepControl");
    Boolean (*autoSleepDisabled)(void) = find("IsAutoSlpControlDisabled");
    uint8_t (*sleepTimeout)(void) = find("GetSleepTimeout");
    void (*setSleepTimeout)(uint8_t) = find("SetSleepTimeout");
    OSErr (*stateInstall)(void *) = find("PMgrStateQInstall"), (*stateRemove)(void *) = find("PMgrStateQRemove");
    short (*selectors)(void) = find("PMSelectorCount");
    uint32_t (*features)(void) = find("PMFeatures");
    if (failures) return 1;
    uint8_t queued[32] = { 0 };
    enableIdle();
    disableIdle();
    sleepInstall(queued);
    sleepRemove(queued);
    autoSleep(0);
    setSleepTimeout(5);
    check(activity(0) == -4 && activity(1) == -4 && delayIdle() == -4 && lastActivity(queued) == -4 && idleUpdate() == 0, "UpdateSystemActivity");
    check(autoSleepDisabled() == 0 && sleepTimeout() == 0, "no sleep to control");
    check(stateInstall(queued) == -4 && stateRemove(queued) == -4 && selectors() == 0 && features() == 0, "no Power Manager features");

    // The hard disk and dimming.
    uint8_t (*diskTimeout)(void) = find("GetHardDiskTimeout"), (*dimTimeout)(void) = find("GetDimmingTimeout");
    void (*setDiskTimeout)(uint8_t) = find("SetHardDiskTimeout"), (*setDimTimeout)(uint8_t) = find("SetDimmingTimeout");
    Boolean (*diskPowered)(void) = find("HardDiskPowered"), (*spindownDisabled)(void) = find("IsSpindownDisabled");
    void (*spinDown)(void) = find("SpinDownHardDisk"), (*disableSpindown)(Boolean) = find("SetSpindownDisable");
    OSErr (*diskInstall)(void *) = find("HardDiskQInstall"), (*diskRemove)(void *) = find("HardDiskQRemove");
    short (*diskMode)(void) = find("GetSCSIDiskModeAddress");
    void (*setDiskMode)(short) = find("SetSCSIDiskModeAddress");
    void (*dimming)(Boolean) = find("DimmingControl"), (*setDimSuspend)(Boolean) = find("SetDimSuspendState");
    Boolean (*dimmingDisabled)(void) = find("IsDimmingControlDisabled"), (*dimSuspend)(void) = find("GetDimSuspendState");
    if (failures) return 1;
    setDiskTimeout(3);
    setDimTimeout(3);
    spinDown();
    disableSpindown(1);
    setDiskMode(2);
    dimming(1);
    setDimSuspend(1);
    check(diskTimeout() == 0 && diskPowered() == 0 && spindownDisabled() == 0 && diskMode() == 0 && diskInstall(queued) == -4
          && diskRemove(queued) == -4, "the hard disk");
    check(dimTimeout() == 0 && dimmingDisabled() == 0 && dimSuspend() == 0, "dimming");

    // Timers.
    OSErr (*disableWake)(void) = find("DisableWUTime"), (*setWake)(long) = find("SetWUTime"), (*getWake)(long *, uint8_t *) = find("GetWUTime");
    void (*wakeupTimer)(void *) = find("GetWakeupTimer"), (*setWakeupTimer)(void *) = find("SetWakeupTimer");
    OSErr (*startupTimer)(void *) = find("GetStartupTimer"), (*setStartupTimer)(void *) = find("SetStartupTimer");
    if (failures) return 1;
    long wake = 9;
    uint8_t flag = 9, timer[8];
    memset(timer, 0x55, sizeof timer);
    wakeupTimer(timer);
    wakeupTimer(NULL);
    setWakeupTimer(timer);
    check(disableWake() == -4 && setWake(100) == -4 && getWake(&wake, &flag) == -4 && wake == 0 && flag == 0 && getWake(NULL, NULL) == -4,
          "GetWUTime");
    check(memcmp(timer, "\0\0\0\0\0\0\x55\x55", 8) == 0, "GetWakeupTimer: six bytes of zeros");
    check(startupTimer(timer) == -4 && setStartupTimer(timer) == -4 && timer[0] == 0 && timer[6] == 0x55, "GetStartupTimer");

    // The modem, the serial ports and sound.
    OSErr (*modem)(uint8_t *) = find("ModemStatus"), (*mixer)(uint8_t *) = find("GetSoundMixerState"), (*setMixer)(uint8_t *) = find("SetSoundMixerState");
    uint32_t (*modemInfo)(void) = find("GetIntModemInfo");
    void (*setModem)(short) = find("SetIntModemState");
    void (*aOn)(void) = find("AOn"), (*aOnIgnore)(void) = find("AOnIgnoreModem"), (*bOn)(void) = find("BOn"), (*aOff)(void) = find("AOff");
    void (*bOff)(void) = find("BOff");
    if (failures) return 1;
    aOn();
    aOnIgnore();
    bOn();
    aOff();
    bOff();
    setModem(1);
    status = 9;
    check(modem(&status) == -4 && status == 0 && modem(NULL) == -4 && modemInfo() == 0, "ModemStatus");
    status = 9;
    check(mixer(&status) == -4 && status == 9 && setMixer(&status) == -4, "GetSoundMixerState");

    // Universal procedure pointers, each of which is its procedure.
    void *(*newSleep)(void *) = find("NewSleepQUPP"), *(*newSpindown)(void *) = find("NewHDSpindownUPP");
    void *(*newState)(void *) = find("NewPMgrStateChangeUPP");
    void (*disposeSleep)(void *) = find("DisposeSleepQUPP"), (*disposeSpindown)(void *) = find("DisposeHDSpindownUPP");
    void (*disposeState)(void *) = find("DisposePMgrStateChangeUPP");
    long (*invokeSleep)(long, void *, void *) = find("InvokeSleepQUPP");
    void (*invokeSpindown)(void *, void *) = find("InvokeHDSpindownUPP");
    void (*invokeState)(void *, long, void *) = find("InvokePMgrStateChangeUPP");
    if (failures) return 1;
    void *sleepUPP = newSleep(sleepProcedure), *spindownUPP = newSpindown(spindownProcedure), *stateUPP = newState(stateProcedure);
    check(sleepUPP == (void *)sleepProcedure && spindownUPP == (void *)spindownProcedure && stateUPP == (void *)stateProcedure, "NewSleepQUPP");
    check(invokeSleep(3, &slept, sleepUPP) == 7 && slept == 3 && invokeSleep(3, &slept, NULL) == 0, "InvokeSleepQUPP");
    invokeSpindown(&spun, spindownUPP);
    invokeSpindown(&spun, NULL);
    invokeState(&changed, 0x30, stateUPP);
    invokeState(&changed, 0x30, NULL);
    check(spun == 1 && changed == 0x30, "InvokeHDSpindownUPP and InvokePMgrStateChangeUPP");
    disposeSleep(sleepUPP);
    disposeSpindown(spindownUPP);
    disposeState(stateUPP);

    if (failures) return 1;
    printf("the Power Manager loads and answers\n");
    return 0;
}
