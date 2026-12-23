// The public interface of CoreAudio, called through its headers. The checks hold for the system's library too, but for those that start a
// device: they are only made with this one, over the platform library in MockPlatform.c. So nothing is heard, recorded or changed on the machine
// the test runs on.
#import <CoreAudio/CoreAudio.h>
#import <CoreAudio/AudioDriverPlugIn.h>
#import <CoreAudio/AudioHardwareTapping.h>
#import <CoreAudio/CATapDescription.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#include <mach/mach_time.h>
#include <stdatomic.h>

static int passed, failed;
#define CHECK(condition) do { if (condition) passed++; else { failed++; printf("line %d: %s\n", __LINE__, #condition); } } while (0)
#define STATUS(expression, expected) do { OSStatus given = (expression), wanted = (expected); if (given == wanted) passed++; \
    else { failed++; printf("line %d: %s gave %d, not %d\n", __LINE__, #expression, (int)given, (int)wanted); } } while (0)

static AudioObjectPropertyAddress at(UInt32 selector, UInt32 scope) { return (AudioObjectPropertyAddress){selector, scope, 0}; }
static AudioObjectPropertyAddress global(UInt32 selector) { return at(selector, kAudioObjectPropertyScopeGlobal); }
static OSStatus get(AudioObjectID object, AudioObjectPropertyAddress address, UInt32 *size, void *data) {
    return AudioObjectGetPropertyData(object, &address, 0, NULL, size, data);
}
static UInt32 word(AudioObjectID object, AudioObjectPropertyAddress address) {
    UInt32 value = 0xEEEEEEEE, size = 4;
    CHECK(get(object, address, &size, &value) == 0 && size == 4);
    return value;
}
static NSString *text(AudioObjectID object, UInt32 selector) {
    CFStringRef value = NULL;
    UInt32 size = sizeof value;
    STATUS(get(object, global(selector), &size, &value), 0);
    return CFBridgingRelease(value);
}
static UInt32 sizeOf(AudioObjectID object, AudioObjectPropertyAddress address) {
    UInt32 size = 0xEEEE;
    STATUS(AudioObjectGetPropertyDataSize(object, &address, 0, NULL, &size), 0);
    return size;
}
static Boolean settable(AudioObjectID object, UInt32 selector) {
    AudioObjectPropertyAddress address = global(selector);
    Boolean value = 9;
    STATUS(AudioObjectIsPropertySettable(object, &address, &value), 0);
    return value;
}
enum { nothing = 99999, unknown = 'xxxx' };

static void testSystemObject(void) {
    CHECK(word(kAudioObjectSystemObject, global(kAudioObjectPropertyClass)) == kAudioSystemObjectClassID);
    CHECK(word(kAudioObjectSystemObject, global(kAudioObjectPropertyOwner)) == 0);
    AudioObjectPropertyAddress address = global(kAudioObjectPropertyBaseClass);
    CHECK(!AudioObjectHasProperty(kAudioObjectSystemObject, &address));
    address = global(kAudioHardwarePropertyDefaultOutputDevice);
    CHECK(AudioObjectHasProperty(kAudioObjectSystemObject, &address));
    CHECK(settable(kAudioObjectSystemObject, kAudioHardwarePropertyDefaultOutputDevice));
    CHECK(!settable(kAudioObjectSystemObject, kAudioHardwarePropertyDevices));
    // One value needs its size, and nothing else.
    UInt32 values[256];
    for (UInt32 room = 0; room <= 12; room += 2) {
        UInt32 size = room;
        STATUS(get(1, address, &size, values), room == 4 ? 0 : kAudioHardwareBadPropertySizeError);
        CHECK(size == (room == 4 ? 4 : 0));
    }
    // A list is cut.
    UInt32 all = sizeOf(1, global(kAudioHardwarePropertyDevices));
    CHECK(all > 0 && all % 4 == 0);
    for (UInt32 room = 0; room <= all + 8; room += 2) {
        UInt32 size = room;
        STATUS(get(1, global(kAudioHardwarePropertyDevices), &size, values), 0);
        CHECK(size == MIN(room / 4 * 4, all));
    }
    // The scope and the element don't matter to the system object.
    CHECK(word(1, at(kAudioHardwarePropertyDefaultOutputDevice, kAudioObjectPropertyScopeInput)) == word(1, address));
    const UInt32 selectors[] = {kAudioHardwarePropertyMixStereoToMono, kAudioHardwarePropertyProcessIsAudible, kAudioHardwarePropertyHogModeIsAllowed,
        kAudioHardwarePropertyPowerHint, kAudioHardwarePropertyUserSessionIsActiveOrHeadless, kAudioHardwarePropertyIsInitingOrExiting};
    const UInt32 expected[] = {0, 1, 1, 0, 1, 0};
    for (int index = 0; index < 6; index++) CHECK(word(1, global(selectors[index])) == expected[index]);
}

static void testErrors(void) {
    AudioObjectPropertyAddress address = global(kAudioHardwarePropertyDevices), none = global(unknown);
    UInt32 value = 0, size = 4;
    Boolean flag;
    STATUS(get(nothing, address, &size, &value), kAudioHardwareBadObjectError);
    STATUS(AudioObjectGetPropertyDataSize(nothing, &address, 0, NULL, &size), kAudioHardwareBadObjectError);
    STATUS(AudioObjectIsPropertySettable(nothing, &address, &flag), kAudioHardwareBadObjectError);
    CHECK(!AudioObjectHasProperty(nothing, &address));
    STATUS(AudioObjectGetPropertyDataSize(1, &none, 0, NULL, &size), kAudioHardwareUnknownPropertyError);
    STATUS(AudioObjectSetPropertyData(1, &none, 0, NULL, 4, &value), kAudioHardwareUnknownPropertyError);
    STATUS(AudioObjectSetPropertyData(nothing, &address, 0, NULL, 4, &value), kAudioHardwareBadObjectError);
    STATUS(AudioObjectSetPropertyData(1, &address, 0, NULL, 4, &value), kAudioHardwareIllegalOperationError);
    AudioObjectShow(nothing);
}

static void testLookups(AudioDeviceID device) {
    const UInt32 lookups[] = {kAudioHardwarePropertyTranslateUIDToDevice, kAudioHardwarePropertyTranslateUIDToBox, kAudioHardwarePropertyTranslateUIDToClockDevice,
        kAudioHardwarePropertyTranslateBundleIDToPlugIn, kAudioHardwarePropertyTranslateBundleIDToTransportManager, kAudioHardwarePropertyTranslateUIDToTap};
    CFStringRef name = CFSTR("nothing-of-the-kind");
    UInt32 found, size;
    for (int index = 0; index < 6; index++) {
        AudioObjectPropertyAddress address = global(lookups[index]);
        found = 9, size = 4;
        STATUS(AudioObjectGetPropertyData(1, &address, sizeof name, &name, &size, &found), 0);
        CHECK(found == kAudioObjectUnknown);
        size = 4;
        STATUS(AudioObjectGetPropertyData(1, &address, 4, &name, &size, &found), kAudioHardwareBadPropertySizeError);
    }
    CFStringRef uid = (__bridge_retained CFStringRef)text(device, kAudioDevicePropertyDeviceUID);
    AudioObjectPropertyAddress address = global(kAudioHardwarePropertyTranslateUIDToDevice);
    size = 4;
    STATUS(AudioObjectGetPropertyData(1, &address, sizeof uid, &uid, &size, &found), 0);
    CHECK(found == device);
    AudioValueTranslation translation = {&uid, sizeof uid, &found, sizeof found};
    found = 9, size = sizeof translation;
    STATUS(AudioHardwareGetProperty(kAudioHardwarePropertyDeviceForUID, &size, &translation), 0);
    CHECK(found == device);
    translation.mInputData = &name, found = 9, size = sizeof translation;
    STATUS(AudioHardwareGetProperty(kAudioHardwarePropertyDeviceForUID, &size, &translation), 0);
    CHECK(found == 0);
    CFRelease(uid);
    // Processes.
    pid_t process = getpid();
    address = global(kAudioHardwarePropertyTranslatePIDToProcessObject), size = 4;
    STATUS(AudioObjectGetPropertyData(1, &address, sizeof process, &process, &size, &found), 0);
    CHECK(found != 0 && word(found, global(kAudioObjectPropertyClass)) == kAudioProcessClassID);
    CHECK((pid_t)word(found, global(kAudioProcessPropertyPID)) == process);
    CHECK(word(found, global(kAudioProcessPropertyIsRunningOutput)) == 0);
    process = 1, size = 4, found = 9;
    STATUS(AudioObjectGetPropertyData(1, &address, sizeof process, &process, &size, &found), 0);
    CHECK(found == 0);
}

static void testDevice(AudioDeviceID device) {
    const UInt32 output = kAudioObjectPropertyScopeOutput, input = kAudioObjectPropertyScopeInput;
    CHECK(word(device, global(kAudioObjectPropertyClass)) == kAudioDeviceClassID);
    CHECK(word(device, global(kAudioObjectPropertyBaseClass)) == kAudioObjectClassID);
    CHECK(word(device, global(kAudioObjectPropertyOwner)) == kAudioObjectSystemObject);
    CHECK(text(device, kAudioObjectPropertyName).length > 0);
    CHECK(text(device, kAudioDevicePropertyDeviceUID).length > 0);
    char name[256];
    UInt32 size = sizeof name;
    STATUS(AudioDeviceGetProperty(device, 0, false, kAudioDevicePropertyDeviceName, &size, name), 0);
    CHECK(size == strlen(name) + 1 && [@(name) isEqual:text(device, kAudioObjectPropertyName)]);
    CHECK(word(device, global(kAudioDevicePropertyDeviceIsAlive)) == 1);
    CHECK(word(device, global(kAudioDevicePropertyDeviceIsRunning)) == 0);
    CHECK(word(device, at(kAudioDevicePropertyDeviceCanBeDefaultDevice, output)) == 1);
    CHECK((int)word(device, global(kAudioDevicePropertyHogMode)) == -1);
    // A value of a device needs its size at least.
    double rate = 0;
    for (UInt32 room = 0; room <= 16; room += 4) {
        double values[2] = {0};
        size = room;
        STATUS(get(device, global(kAudioDevicePropertyNominalSampleRate), &size, values), room < 8 ? kAudioHardwareBadPropertySizeError : 0);
        CHECK(size == (room < 8 ? 0 : 8));
        rate = values[0];
    }
    CHECK(rate >= 8000);
    AudioValueRange rates[64];
    size = sizeof rates;
    STATUS(get(device, global(kAudioDevicePropertyAvailableNominalSampleRates), &size, rates), 0);
    BOOL isThere = NO;
    for (UInt32 index = 0; index < size / sizeof *rates; index++) isThere |= rates[index].mMinimum <= rate && rate <= rates[index].mMaximum;
    CHECK(isThere);
    CHECK(settable(device, kAudioDevicePropertyNominalSampleRate) && settable(device, kAudioDevicePropertyBufferFrameSize));
    CHECK(!settable(device, kAudioDevicePropertyTransportType));
    AudioValueRange range;
    size = sizeof range;
    STATUS(get(device, global(kAudioDevicePropertyBufferFrameSizeRange), &size, &range), 0);
    UInt32 frames = word(device, global(kAudioDevicePropertyBufferFrameSize));
    CHECK(range.mMinimum <= frames && frames <= range.mMaximum);

    // The stream.
    AudioStreamID stream = word(device, at(kAudioDevicePropertyStreams, output));
    CHECK(sizeOf(device, at(kAudioDevicePropertyStreams, input)) == 0);
    CHECK(word(stream, global(kAudioObjectPropertyClass)) == kAudioStreamClassID);
    CHECK(word(stream, global(kAudioObjectPropertyOwner)) == device);
    CHECK(word(stream, global(kAudioStreamPropertyDirection)) == 0);
    CHECK(word(stream, global(kAudioStreamPropertyStartingChannel)) == 1);
    AudioStreamBasicDescription format, physical;
    size = sizeof format;
    STATUS(AudioStreamGetProperty(stream, 0, kAudioStreamPropertyVirtualFormat, &size, &format), 0);
    CHECK(format.mSampleRate == rate && format.mFormatID == kAudioFormatLinearPCM && format.mBitsPerChannel == 32);
    CHECK(format.mFormatFlags == (kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked));
    CHECK(format.mBytesPerFrame == 4 * format.mChannelsPerFrame && format.mBytesPerPacket == format.mBytesPerFrame && format.mFramesPerPacket == 1);
    size = sizeof physical;
    STATUS(get(stream, global(kAudioStreamPropertyPhysicalFormat), &size, &physical), 0);
    CHECK(physical.mSampleRate == rate);
    UInt32 formats = sizeOf(stream, global(kAudioStreamPropertyAvailableVirtualFormats));
    CHECK(formats > 0 && formats % sizeof(AudioStreamRangedDescription) == 0);
    AudioBufferList list;
    size = sizeof list;
    STATUS(get(device, at(kAudioDevicePropertyStreamConfiguration, output), &size, &list), 0);
    CHECK(list.mNumberBuffers == 1 && list.mBuffers[0].mNumberChannels == format.mChannelsPerFrame);
    CHECK(list.mBuffers[0].mDataByteSize == frames * format.mBytesPerFrame);
    CHECK(sizeOf(device, at(kAudioDevicePropertyStreamConfiguration, input)) == 8);
    size = 16;
    STATUS(get(device, at(kAudioDevicePropertyStreamConfiguration, output), &size, &list), kAudioHardwareBadPropertySizeError);
    UInt32 channels[2] = {0};
    size = sizeof channels;
    STATUS(get(device, at(kAudioDevicePropertyPreferredChannelsForStereo, output), &size, channels), 0);
    CHECK(channels[0] == 1 && channels[1] == 2);
    CHECK(sizeOf(device, at(kAudioDevicePropertyPreferredChannelLayout, output)) == 12 + 20 * format.mChannelsPerFrame);
    // What a device owns can be asked for by class.
    AudioObjectPropertyAddress owned = global(kAudioObjectPropertyOwnedObjects);
    AudioClassID class = kAudioStreamClassID;
    size = 0;
    STATUS(AudioObjectGetPropertyDataSize(device, &owned, sizeof class, &class, &size), 0);
    CHECK(size == 4);
}

static OSStatus heardHardware(AudioHardwarePropertyID property, void *context) { return 0; }
static OSStatus heardDevice(AudioDeviceID device, UInt32 channel, Boolean isInput, AudioDevicePropertyID property, void *context) { return 0; }
static void testOlderFunctions(AudioDeviceID device) {
    AudioStreamID stream = word(device, at(kAudioDevicePropertyStreams, kAudioObjectPropertyScopeOutput));
    UInt32 size = 9, value;
    Boolean isWritable = 9;
    STATUS(AudioHardwareGetPropertyInfo(kAudioHardwarePropertyDefaultOutputDevice, &size, &isWritable), 0);
    CHECK(size == 4 && isWritable);
    STATUS(AudioHardwareGetPropertyInfo(unknown, &size, &isWritable), kAudioHardwareUnknownPropertyError);
    CHECK(size == 0 && !isWritable);
    STATUS(AudioDeviceGetPropertyInfo(device, 7, true, kAudioDevicePropertyNominalSampleRate, &size, &isWritable), 0);
    CHECK(size == 8 && isWritable);
    STATUS(AudioDeviceGetPropertyInfo(nothing, 0, false, kAudioDevicePropertyNominalSampleRate, NULL, NULL), kAudioHardwareBadDeviceError);
    size = 4;
    STATUS(AudioDeviceGetProperty(stream, 0, false, kAudioObjectPropertyClass, &size, &value), kAudioHardwareBadDeviceError);
    size = 4;
    STATUS(AudioStreamGetProperty(device, 0, kAudioObjectPropertyClass, &size, &value), kAudioHardwareBadStreamError);
    STATUS(AudioStreamGetPropertyInfo(stream, 0, kAudioStreamPropertyVirtualFormat, &size, NULL), 0);
    CHECK(size == 40);
    STATUS(AudioHardwareAddPropertyListener(kAudioHardwarePropertyDefaultOutputDevice, heardHardware, NULL), 0);
    STATUS(AudioHardwareRemovePropertyListener(kAudioHardwarePropertyDefaultOutputDevice, heardHardware), 0);
    STATUS(AudioHardwareRemovePropertyListener(kAudioHardwarePropertyDefaultOutputDevice, heardHardware), 0);
    STATUS(AudioDeviceAddPropertyListener(device, 0, false, kAudioDevicePropertyNominalSampleRate, heardDevice, NULL), 0);
    STATUS(AudioDeviceRemovePropertyListener(device, 0, false, kAudioDevicePropertyNominalSampleRate, heardDevice), 0);
    STATUS(AudioDeviceAddPropertyListener(nothing, 0, false, kAudioDevicePropertyNominalSampleRate, heardDevice, NULL), kAudioHardwareBadDeviceError);
}

static OSStatus heardObject(AudioObjectID object, UInt32 count, const AudioObjectPropertyAddress *addresses, void *context) {
    for (UInt32 index = 0; index < count; index++) if (addresses[index].mSelector == kAudioDevicePropertyNominalSampleRate) atomic_fetch_add((atomic_int *)context, 1);
    return 0;
}
static void testListeners(AudioDeviceID device) {
    AudioObjectPropertyAddress address = global(kAudioDevicePropertyNominalSampleRate), none = global(unknown);
    atomic_int heard = 0;
    STATUS(AudioObjectAddPropertyListener(device, &address, heardObject, &heard), 0);
    STATUS(AudioObjectAddPropertyListener(device, &address, heardObject, &heard), kAudioHardwareIllegalOperationError);
    STATUS(AudioObjectAddPropertyListener(device, &none, heardObject, &heard), 0);
    STATUS(AudioObjectAddPropertyListener(nothing, &address, heardObject, &heard), kAudioHardwareBadObjectError);
    STATUS(AudioObjectRemovePropertyListener(device, &address, heardObject, &heard), 0);
    STATUS(AudioObjectRemovePropertyListener(device, &address, heardObject, &heard), 0);
    STATUS(AudioObjectRemovePropertyListener(device, &none, heardObject, &heard), 0);
    STATUS(AudioObjectRemovePropertyListener(nothing, &address, heardObject, &heard), kAudioHardwareBadObjectError);
    AudioObjectPropertyListenerBlock block = ^(UInt32 count, const AudioObjectPropertyAddress *addresses) {};
    STATUS(AudioObjectAddPropertyListenerBlock(device, &address, NULL, block), 0);
    STATUS(AudioObjectAddPropertyListenerBlock(nothing, &address, NULL, block), kAudioHardwareBadObjectError);
    STATUS(AudioObjectRemovePropertyListenerBlock(device, &address, NULL, block), 0);
    STATUS(AudioObjectRemovePropertyListenerBlock(device, &address, NULL, block), 0);
    STATUS(AudioObjectRemovePropertyListenerBlock(nothing, &address, NULL, block), kAudioHardwareBadObjectError);
}

static OSStatus silent(AudioObjectID device, const AudioTimeStamp *now, const AudioBufferList *input, const AudioTimeStamp *inputTime, AudioBufferList *output,
                       const AudioTimeStamp *outputTime, void *context) { return 0; }
/// Everything about functions for cycles that needs no device to run.
static void testStoppedDevice(AudioDeviceID device) {
    AudioStreamID stream = word(device, at(kAudioDevicePropertyStreams, kAudioObjectPropertyScopeOutput));
    AudioDeviceIOProcID first = NULL, second = NULL, block = NULL, stranger = (AudioDeviceIOProcID)(void *)0x1230;
    STATUS(AudioDeviceCreateIOProcID(device, silent, NULL, &first), 0);
    STATUS(AudioDeviceCreateIOProcID(device, silent, NULL, &second), kAudioHardwareIllegalOperationError);
    STATUS(AudioDeviceCreateIOProcID(device, silent, &first, &second), 0);
    CHECK(first && second && first != second && first != silent);
    STATUS(AudioDeviceCreateIOProcID(nothing, silent, NULL, &block), kAudioHardwareBadDeviceError);
    STATUS(AudioDeviceCreateIOProcID(1, silent, NULL, &block), kAudioHardwareBadDeviceError);
    STATUS(AudioDeviceCreateIOProcID(stream, silent, NULL, &block), kAudioHardwareBadDeviceError);
    STATUS(AudioDeviceCreateIOProcIDWithBlock(&block, device, NULL, ^(const AudioTimeStamp *now, const AudioBufferList *input, const AudioTimeStamp *inputTime,
        AudioBufferList *output, const AudioTimeStamp *outputTime) {}), 0);
    AudioTimeStamp time = {.mSampleTime = 5, .mFlags = kAudioTimeStampSampleTimeValid}, result = {0};
    STATUS(AudioDeviceGetCurrentTime(device, &result), kAudioHardwareNotRunningError);
    STATUS(AudioDeviceTranslateTime(device, &time, &result), kAudioHardwareNotRunningError);
    STATUS(AudioDeviceGetNearestStartTime(device, &time, 0), kAudioHardwareNotRunningError);
    STATUS(AudioDeviceGetCurrentTime(nothing, &result), kAudioHardwareBadDeviceError);
    STATUS(AudioDeviceTranslateTime(nothing, &time, &result), kAudioHardwareBadDeviceError);
    STATUS(AudioDeviceGetNearestStartTime(nothing, &time, 0), kAudioHardwareBadDeviceError);
    STATUS(AudioDeviceStart(nothing, first), kAudioHardwareBadDeviceError);
    STATUS(AudioDeviceStart(device, stranger), kAudioHardwareIllegalOperationError);
    STATUS(AudioDeviceStop(nothing, first), kAudioHardwareBadDeviceError);
    STATUS(AudioDeviceStop(device, first), 0);
    STATUS(AudioDeviceStop(device, stranger), 0);
    STATUS(AudioDeviceStop(device, NULL), 0);
    STATUS(AudioDeviceDestroyIOProcID(device, first), 0);
    STATUS(AudioDeviceDestroyIOProcID(device, first), 0);
    STATUS(AudioDeviceDestroyIOProcID(device, second), 0);
    STATUS(AudioDeviceDestroyIOProcID(device, block), 0);
    STATUS(AudioDeviceDestroyIOProcID(nothing, second), kAudioHardwareBadDeviceError);
    STATUS(AudioDeviceAddIOProc(device, silent, NULL), 0);
    STATUS(AudioDeviceAddIOProc(device, silent, NULL), kAudioHardwareIllegalOperationError);
    STATUS(AudioDeviceAddIOProc(nothing, silent, NULL), kAudioHardwareBadDeviceError);
    STATUS(AudioDeviceRemoveIOProc(device, silent), 0);
    STATUS(AudioDeviceRemoveIOProc(device, silent), 0);
    AudioBufferList list = {0};
    STATUS(AudioDeviceRead(device, &time, &list), kAudioHardwareUnsupportedOperationError);
    STATUS(AudioDeviceRead(nothing, &time, &list), kAudioHardwareBadDeviceError);
    STATUS(AudioHardwareDestroyAggregateDevice(nothing), 0);
#if !TARGET_OS_MACCATALYST
    STATUS(AudioHardwareDestroyProcessTap(nothing), 0);
#endif
    UInt32 size = 4, value = 0;
    AudioDriverPlugInHostInfo host = {0};
    STATUS(AudioDriverPlugInOpen(&host), kAudioHardwareUnsupportedOperationError);
    STATUS(AudioDriverPlugInClose(nothing), kAudioHardwareUnsupportedOperationError);
    STATUS(AudioDriverPlugInDeviceGetPropertyInfo(device, 0, false, unknown, &size, NULL), kAudioHardwareUnsupportedOperationError);
    STATUS(AudioDriverPlugInDeviceGetProperty(device, 0, false, unknown, &size, &value), kAudioHardwareUnsupportedOperationError);
    STATUS(AudioDriverPlugInDeviceSetProperty(nothing, NULL, 0, false, unknown, 4, &value), kAudioHardwareUnsupportedOperationError);
    STATUS(AudioDriverPlugInStreamGetPropertyInfo(device, 0, 0, unknown, &size, NULL), kAudioHardwareUnsupportedOperationError);
    STATUS(AudioDriverPlugInStreamGetProperty(device, 0, 0, unknown, &size, &value), kAudioHardwareUnsupportedOperationError);
    STATUS(AudioDriverPlugInStreamSetProperty(nothing, 0, NULL, 0, unknown, 4, &value), kAudioHardwareUnsupportedOperationError);
}

static void testHostTime(void) {
    mach_timebase_info_data_t base;
    mach_timebase_info(&base);
    CHECK(fabs(AudioGetHostClockFrequency() - 1e9 * base.denom / base.numer) < 1);
    CHECK(AudioGetHostClockMinimumTimeDelta() == 1);
    UInt64 second = AudioConvertNanosToHostTime(1000000000);
    CHECK(second == (UInt64)AudioGetHostClockFrequency());
    CHECK(AudioConvertHostTimeToNanos(second) == 1000000000);
    UInt64 before = mach_absolute_time(), now = AudioGetCurrentHostTime(), after = mach_absolute_time();
    CHECK(before <= now && now <= after);
}

static void checkTap(CATapDescription *tap, NSArray *processes, BOOL mono, BOOL exclusive, BOOL mixdown, NSString *device, NSNumber *stream) {
    CHECK([tap.processes isEqual:processes] && [tap.bundleIDs isEqual:@[]]);
    CHECK(tap.mono == mono && tap.exclusive == exclusive && tap.mixdown == mixdown);
    CHECK(tap.privateTap && tap.processRestoreEnabled && tap.muteBehavior == CATapUnmuted);
    CHECK(tap.name == nil && tap.UUID != nil);
    CHECK((tap.deviceUID == device || [tap.deviceUID isEqual:device]) && (tap.stream == stream || [tap.stream isEqual:stream]));
}
static void testTapDescriptions(void) {
    NSArray *processes = @[@5, @6];
    checkTap([CATapDescription new], @[], NO, NO, NO, nil, nil);
    checkTap([[CATapDescription alloc] initStereoMixdownOfProcesses:processes], processes, NO, NO, YES, nil, nil);
    checkTap([[CATapDescription alloc] initStereoGlobalTapButExcludeProcesses:processes], processes, NO, YES, YES, nil, nil);
    checkTap([[CATapDescription alloc] initMonoMixdownOfProcesses:processes], processes, YES, NO, YES, nil, nil);
    checkTap([[CATapDescription alloc] initMonoGlobalTapButExcludeProcesses:processes], processes, YES, YES, YES, nil, nil);
    checkTap([[CATapDescription alloc] initWithProcesses:processes andDeviceUID:@"uid" withStream:2], processes, NO, NO, NO, @"uid", @2);
    checkTap([[CATapDescription alloc] initExcludingProcesses:processes andDeviceUID:@"uid" withStream:0], processes, NO, YES, NO, @"uid", @0);
    CATapDescription *one = [CATapDescription new], *other = [CATapDescription new];
    CHECK(![one.UUID isEqual:other.UUID]);
    other.UUID = one.UUID;
    CHECK(![one isEqual:other]);
    CHECK(![one respondsToSelector:@selector(copyWithZone:)] && ![one respondsToSelector:@selector(encodeWithCoder:)]);
    one.name = @"name", one.muteBehavior = CATapMutedWhenTapped, one.privateTap = NO;
    CHECK([one.name isEqual:@"name"] && one.muteBehavior == CATapMutedWhenTapped && !one.privateTap);
}

// MARK: - Only with this library

/// What a function for cycles was called with.
struct Calls {
    atomic_int count, frames, wrong;
    float level;
    double lastSample;
    AudioDeviceIOProcID stopsItself;
    float heard;
};
static OSStatus play(AudioObjectID device, const AudioTimeStamp *now, const AudioBufferList *input, const AudioTimeStamp *inputTime, AudioBufferList *output,
                     const AudioTimeStamp *outputTime, void *context) {
    struct Calls *calls = context;
    const UInt32 flags = kAudioTimeStampSampleTimeValid | kAudioTimeStampHostTimeValid | kAudioTimeStampRateScalarValid;
    AudioBuffer *buffer = &output->mBuffers[0];
    if (input->mNumberBuffers != 0 || output->mNumberBuffers != 1 || outputTime->mFlags != flags || now->mFlags != flags) calls->wrong++;
    if (calls->count > 0 && outputTime->mSampleTime != calls->lastSample + calls->frames) calls->wrong++;
    float *samples = buffer->mData;
    for (UInt32 index = 0; index < buffer->mDataByteSize / 4; index++) {
        if (samples[index] != 0) calls->wrong++;
        samples[index] = calls->level;
    }
    calls->frames = buffer->mDataByteSize / 4 / buffer->mNumberChannels;
    calls->lastSample = outputTime->mSampleTime;
    calls->count++;
    if (calls->stopsItself) AudioDeviceStop(device, calls->stopsItself);
    return 0;
}
static OSStatus record(AudioObjectID device, const AudioTimeStamp *now, const AudioBufferList *input, const AudioTimeStamp *inputTime, AudioBufferList *output,
                       const AudioTimeStamp *outputTime, void *context) {
    struct Calls *calls = context;
    if (input->mNumberBuffers != 1 || output->mNumberBuffers != 0 || !(inputTime->mFlags & kAudioTimeStampSampleTimeValid)) calls->wrong++;
    calls->frames = input->mBuffers[0].mDataByteSize / 4;
    calls->heard = *(float *)input->mBuffers[0].mData;
    calls->count++;
    return 0;
}
static BOOL waitFor(BOOL (^condition)(void)) {
    for (int turn = 0; turn < 300; turn++) {
        if (condition()) return YES;
        [NSRunLoop.mainRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.01]];
    }
    return NO;
}

static void testRunningDevice(AudioDeviceID device, int (*heard)(void), int (*openStreams)(void), float (*loudest)(void)) {
    __block struct Calls first = {.level = 0.25}, second = {.level = 0.5}, self = {.level = 0};
    struct Calls *one = &first, *two = &second, *own = &self;
    AudioDeviceIOProcID firstID, secondID, ownID;
    STATUS(AudioDeviceCreateIOProcID(device, play, one, &firstID), 0);
    STATUS(AudioDeviceCreateIOProcID(device, play, two, &secondID), 0);
    STATUS(AudioDeviceCreateIOProcID(device, play, own, &ownID), 0);
    AudioObjectPropertyAddress running = global(kAudioDevicePropertyDeviceIsRunning);
    __block atomic_int changes = 0;
    dispatch_queue_t queue = dispatch_queue_create("listener", NULL);
    AudioObjectPropertyListenerBlock listener = ^(UInt32 count, const AudioObjectPropertyAddress *addresses) {
        dispatch_assert_queue(queue);
        if (addresses[0].mSelector == kAudioDevicePropertyDeviceIsRunning) changes++;
    };
    STATUS(AudioObjectAddPropertyListenerBlock(device, &running, queue, listener), 0);
    STATUS(AudioDeviceStart(device, firstID), 0);
    CHECK(word(device, running) == 1);
    CHECK(waitFor(^BOOL { return one->count > 4 && heard() > 0; }));
    CHECK(waitFor(^BOOL { return changes == 1; }));
    CHECK(openStreams() == 1 && one->wrong == 0 && one->frames == 512 && two->count == 0);
    // Both are added up, over samples that are zero for each.
    STATUS(AudioDeviceStart(device, secondID), 0);
    CHECK(waitFor(^BOOL { return two->count > 4; }));
    CHECK(two->wrong == 0);
    CHECK(waitFor(^BOOL { return loudest() == 0.75; }));
    // One that stops itself is called once.
    own->stopsItself = ownID;
    STATUS(AudioDeviceStart(device, ownID), 0);
    CHECK(waitFor(^BOOL { return own->count > 0; }));
    int before = one->count;
    CHECK(waitFor(^BOOL { return one->count > before + 4; }));
    CHECK(own->count == 1);

    // The time.
    AudioTimeStamp now = {0}, later = {0}, result = {0};
    STATUS(AudioDeviceGetCurrentTime(device, &now), 0);
    CHECK(now.mSampleTime > 0 && now.mRateScalar == 1);
    later.mFlags = kAudioTimeStampSampleTimeValid, later.mSampleTime = now.mSampleTime + 48000;
    STATUS(AudioDeviceTranslateTime(device, &later, &result), 0);
    CHECK(result.mFlags == (kAudioTimeStampSampleTimeValid | kAudioTimeStampHostTimeValid | kAudioTimeStampRateScalarValid));
    CHECK(fabs(((double)result.mHostTime - (double)now.mHostTime) / AudioGetHostClockFrequency() - 1) < 0.05);
    later.mSampleTime = 0;
    STATUS(AudioDeviceGetNearestStartTime(device, &later, 0), 0);
    CHECK(later.mSampleTime >= now.mSampleTime);
    AudioTimeStamp none = {0};
    STATUS(AudioDeviceTranslateTime(device, &none, &result), kAudioHardwareIllegalOperationError);

    // After it is stopped a function isn't called any more.
    STATUS(AudioDeviceStop(device, secondID), 0);
    int stopped = two->count;
    CHECK(waitFor(^BOOL { return one->count > before + 10; }));
    CHECK(two->count == stopped);
    // It starts again at a time to come.
    STATUS(AudioDeviceGetCurrentTime(device, &later), 0);
    later.mFlags = kAudioTimeStampSampleTimeValid, later.mSampleTime += 9600;
    double due = later.mSampleTime;
    two->count = 0;
    STATUS(AudioDeviceStartAtTime(device, secondID, &later, 0), 0);
    CHECK(later.mSampleTime == due);
    CHECK(waitFor(^BOOL { return two->count > 0; }));
    CHECK(one->lastSample + one->frames > due);

    // Another rate and size, while it runs.
    double rate = 44100;
    AudioObjectPropertyAddress address = global(kAudioDevicePropertyNominalSampleRate);
    __block atomic_int rates = 0;
    atomic_int *heardRates = &rates;
    STATUS(AudioObjectAddPropertyListener(device, &address, heardObject, heardRates), 0);
    STATUS(AudioObjectSetPropertyData(device, &address, 0, NULL, sizeof rate, &rate), 0);
    CHECK(waitFor(^BOOL { return *heardRates == 1; }));
    STATUS(AudioObjectSetPropertyData(device, &address, 0, NULL, sizeof rate, &rate), 0);
    rate = 12345;
    STATUS(AudioObjectSetPropertyData(device, &address, 0, NULL, sizeof rate, &rate), kAudioDeviceUnsupportedFormatError);
    STATUS(AudioObjectSetPropertyData(device, &address, 0, NULL, 4, &rate), kAudioHardwareBadPropertySizeError);
    UInt32 frames = 128;
    address = global(kAudioDevicePropertyBufferFrameSize);
    STATUS(AudioObjectSetPropertyData(device, &address, 0, NULL, sizeof frames, &frames), 0);
    CHECK(waitFor(^BOOL { return one->frames == 128; }));
    CHECK(word(device, running) == 1 && openStreams() == 1);
    AudioStreamBasicDescription format;
    UInt32 size = sizeof format;
    STATUS(get(device, at(kAudioDevicePropertyStreamFormat, kAudioObjectPropertyScopeOutput), &size, &format), 0);
    CHECK(format.mSampleRate == 44100);

    STATUS(AudioDeviceDestroyIOProcID(device, firstID), 0);
    STATUS(AudioDeviceDestroyIOProcID(device, secondID), 0);
    STATUS(AudioDeviceDestroyIOProcID(device, ownID), 0);
    CHECK(waitFor(^BOOL { return changes == 2; }));
    CHECK(word(device, running) == 0 && openStreams() == 0);
    STATUS(AudioDeviceGetCurrentTime(device, &now), kAudioHardwareNotRunningError);
    CHECK(*heardRates == 1);

    // From another thread, with a block on a queue.
    __block atomic_int blocks = 0;
    __block AudioDeviceIOProcID blockID;
    dispatch_queue_t cycles = dispatch_queue_create("cycles", NULL);
    __block atomic_bool done = false;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        AudioDeviceCreateIOProcIDWithBlock(&blockID, device, cycles, ^(const AudioTimeStamp *time, const AudioBufferList *input, const AudioTimeStamp *inputTime,
            AudioBufferList *output, const AudioTimeStamp *outputTime) {
            dispatch_assert_queue(cycles);
            blocks++;
        });
        AudioDeviceStart(device, blockID);
        done = true;
    });
    CHECK(waitFor(^BOOL { return done && blocks > 4; }));
    dispatch_sync(cycles, ^{ STATUS(AudioDeviceStop(device, blockID), 0); });
    STATUS(AudioDeviceDestroyIOProcID(device, blockID), 0);
    CHECK(openStreams() == 0);
    AudioObjectID made = 7;
    STATUS(AudioHardwareCreateAggregateDevice((__bridge CFDictionaryRef)@{@kAudioAggregateDeviceUIDKey: @"uid"}, &made), kAudioHardwareUnsupportedOperationError);
    CHECK(made == 0);
}

static void testRecording(void) {
    AudioDeviceID device = word(1, global(kAudioHardwarePropertyDefaultInputDevice));
    CHECK(device != 0);
    CHECK(sizeOf(device, at(kAudioDevicePropertyStreams, kAudioObjectPropertyScopeInput)) == 4);
    CHECK(sizeOf(device, at(kAudioDevicePropertyStreams, kAudioObjectPropertyScopeOutput)) == 0);
    struct Calls calls = {0}, *all = &calls;
    AudioDeviceIOProcID id;
    STATUS(AudioDeviceCreateIOProcID(device, record, all, &id), 0);
    STATUS(AudioDeviceStart(device, id), 0);
    CHECK(waitFor(^BOOL { return all->count > 4; }));
    STATUS(AudioDeviceStop(device, id), 0);
    CHECK(all->wrong == 0 && all->frames == 512 && all->heard == 0.25);
    STATUS(AudioDeviceDestroyIOProcID(device, id), 0);
}

int main(void) {
    @autoreleasepool {
        AudioDeviceID device = word(kAudioObjectSystemObject, global(kAudioHardwarePropertyDefaultOutputDevice));
        testSystemObject();
        testErrors();
        testHostTime();
        testTapDescriptions();
        // A machine of the system's can do without a device.
        BOOL isOurs = device && [text(device, kAudioDevicePropertyDeviceUID) hasPrefix:@"org.tunki."];
        if (device) {
            testLookups(device);
            testDevice(device);
            testOlderFunctions(device);
            testListeners(device);
            testStoppedDevice(device);
        }
        const char *platform = getenv("TKP_PLATFORM_LIBRARY");
        void *mock = isOurs && platform ? dlopen(platform, RTLD_NOW) : NULL;
        if (mock) {
            testRunningDevice(device, dlsym(mock, "mockHeard"), dlsym(mock, "mockOpen"), dlsym(mock, "mockLoudest"));
            testRecording();
        }
        printf("%d passed, %d failed%s\n", passed, failed, mock ? "" : isOurs ? ", without the platform library" : ", with the system's library");
    }
    return failed ? 1 : 0;
}
