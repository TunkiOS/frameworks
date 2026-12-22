#pragma once
#include <os/availability.h>
#include <CoreMediaIO/CMIOHardwareObject.h>
#include <CoreMedia/CMTime.h>
#include <CoreMedia/CMSimpleQueue.h>
#include <CoreMedia/CMSampleBuffer.h>

typedef CMIOObjectID CMIOStreamID;
typedef void (*CMIODeviceStreamQueueAlteredProc)(CMIOStreamID, void *, void *);

#ifdef __cplusplus
extern "C" {
#endif

struct API_AVAILABLE(macos(10.7)) CMIOStreamDeck {
    UInt32 mStatus;
    UInt32 mState;
    UInt32 mState2;
};
typedef struct CMIOStreamDeck CMIOStreamDeck;

enum {
    kCMIOStreamClassID = 'astr',
    kCMIOStreamUnknown = kCMIOObjectUnknown
};

enum {
    kCMIODeckStatusBusy = 1UL,
    kCMIODeckStatusLocal = 2UL,
    kCMIODeckStatusNotThreaded = 3UL,
    kCMIODeckStatusTapeInserted = 4UL,
    kCMIODeckStatusOpcode = 5UL,
    kCMIODeckStatusSearchingForDevice = 6UL,
    kCMIODeckStatusNoDevice = 7UL
};

enum {
    kCMIODeckStateStop = 0UL,
    kCMIODeckStatePlay = 1UL,
    kCMIODeckStatePause = 2UL,
    kCMIODeckStatePlaySlow = 3UL,
    kCMIODeckStateReverseSlow = 4UL,
    kCMIODeckStatePlayReverse = 5UL,
    kCMIODeckStateFastForward = 6UL,
    kCMIODeckStateFastRewind = 7UL
};

enum {
    kCMIODeckShuttleReverseHighSpeed = -10,
    kCMIODeckShuttleReverseFastest = -9,
    kCMIODeckShuttleReverseFaster = -8,
    kCMIODeckShuttleReverseFast = -7,
    kCMIODeckShuttleReverse1x = -6,
    kCMIODeckShuttleReverseSlow3 = -5,
    kCMIODeckShuttleReverseSlow2 = -4,
    kCMIODeckShuttleReverseSlow1 = -3,
    kCMIODeckShuttleReverseSlowest = -2,
    kCMIODeckShuttlePlayPreviousFrame = -1,
    kCMIODeckShuttlePause = 0,
    kCMIODeckShuttlePlayNextFrame = 1,
    kCMIODeckShuttlePlaySlowest = 2,
    kCMIODeckShuttlePlaySlow1 = 3,
    kCMIODeckShuttlePlaySlow2 = 4,
    kCMIODeckShuttlePlaySlow3 = 5,
    kCMIODeckShuttlePlay1x = 6,
    kCMIODeckShuttlePlayFast = 7,
    kCMIODeckShuttlePlayFaster = 8,
    kCMIODeckShuttlePlayFastest = 9,
    kCMIODeckShuttlePlayHighSpeed = 10
};

enum {
    kCMIOStreamPropertyDirection = 'sdir',
    kCMIOStreamPropertyTerminalType = 'term',
    kCMIOStreamPropertyStartingChannel = 'schn',
    kCMIOStreamPropertyLatency = 'ltnc',
    kCMIOStreamPropertyFormatDescription = 'pft ',
    kCMIOStreamPropertyFormatDescriptions = 'pfta',
    kCMIOStreamPropertyStillImage = 'stmg',
    kCMIOStreamPropertyStillImageFormatDescriptions = 'stft',
    kCMIOStreamPropertyFrameRate = 'nfrt',
    kCMIOStreamPropertyMinimumFrameRate = 'mfrt',
    kCMIOStreamPropertyFrameRates = 'nfr#',
    kCMIOStreamPropertyFrameRateRanges = 'frrg',
    kCMIOStreamPropertyNoDataTimeoutInMSec = 'pmn1',
    kCMIOStreamPropertyDeviceSyncTimeoutInMSec = 'pmn2',
    kCMIOStreamPropertyNoDataEventCount = 'pmn3',
    kCMIOStreamPropertyOutputBufferUnderrunCount = 'pmou',
    kCMIOStreamPropertyOutputBufferRepeatCount = 'pmor',
    kCMIOStreamPropertyOutputBufferQueueSize = 'pmoq',
    kCMIOStreamPropertyOutputBuffersRequiredForStartup = 'pmos',
    kCMIOStreamPropertyOutputBuffersNeededForThrottledPlayback = 'miff',
    kCMIOStreamPropertyFirstOutputPresentationTimeStamp = 'popt',
    kCMIOStreamPropertyEndOfData = 'pmed',
    kCMIOStreamPropertyClock = 'pmcl',
    kCMIOStreamPropertyCanProcessDeckCommand = 'pdcd',
    kCMIOStreamPropertyDeck = 'deck',
    kCMIOStreamPropertyDeckFrameNumber = 'tcod',
    kCMIOStreamPropertyDeckDropness = 'drop',
    kCMIOStreamPropertyDeckThreaded = 'thrd',
    kCMIOStreamPropertyDeckLocal = 'locl',
    kCMIOStreamPropertyDeckCueing = 'cuec',
    kCMIOStreamPropertyInitialPresentationTimeStampForLinkedAndSyncedAudio = 'ipls',
    kCMIOStreamPropertyScheduledOutputNotificationProc = 'sonp',
    kCMIOStreamPropertyPreferredFormatDescription = 'prfd',
    kCMIOStreamPropertyPreferredFrameRate = 'prfr'
};
extern OSStatus CMIOStreamCopyBufferQueue(CMIOStreamID streamID, CMIODeviceStreamQueueAlteredProc queueAlteredProc, void *queueAlteredRefCon, CMSimpleQueueRef *queue) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOStreamDeckPlay(CMIOStreamID streamID) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOStreamDeckStop(CMIOStreamID streamID) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOStreamDeckJog(CMIOStreamID streamID, SInt32 speed) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOStreamDeckCueTo(CMIOStreamID streamID, UInt64 frameNumber, Boolean playOnCue) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOStreamClockCreate(CFAllocatorRef allocator, CFStringRef clockName, const void *sourceIdentifier, CMTime getTimeCallMinimumInterval, UInt32 numberOfEventsForRateSmoothing, UInt32 numberOfAveragesForRateSmoothing, CFTypeRef *clock) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOStreamClockPostTimingEvent(CMTime eventTime, UInt64 hostTime, Boolean resynchronize, CFTypeRef clock) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOStreamClockInvalidate(CFTypeRef clock) API_AVAILABLE(macos(10.7));
extern CMTime CMIOStreamClockConvertHostTimeToDeviceTime(UInt64 hostTime, CFTypeRef clock) API_AVAILABLE(macos(10.7));
typedef void (*CMIOStreamScheduledOutputNotificationProc)(UInt64, UInt64, void *);

#pragma pack(push, 4)
struct API_AVAILABLE(macos(10.8)) CMIOStreamScheduledOutputNotificationProcAndRefCon {
    CMIOStreamScheduledOutputNotificationProc scheduledOutputNotificationProc;
    void *scheduledOutputNotificationRefCon;
};
#pragma pack(pop)
typedef struct CMIOStreamScheduledOutputNotificationProcAndRefCon CMIOStreamScheduledOutputNotificationProcAndRefCon;

#ifdef __cplusplus
}
#endif
