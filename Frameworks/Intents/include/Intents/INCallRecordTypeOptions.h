#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) INCallRecordTypeOptions : NSUInteger;
typedef enum INCallRecordTypeOptions INCallRecordTypeOptions;

/// The kinds of calls there were, as a set.
enum API_AVAILABLE(ios(10.0), macos(12.0), watchos(3.2)) API_UNAVAILABLE(tvos) INCallRecordTypeOptions : NSUInteger {
    /// Outgoing.
    INCallRecordTypeOptionOutgoing = (1UL << 0),
    /// Missed.
    INCallRecordTypeOptionMissed = (1UL << 1),
    /// Received.
    INCallRecordTypeOptionReceived = (1UL << 2),
    /// Latest.
    INCallRecordTypeOptionLatest API_AVAILABLE(ios(11.0), watchos(4.0)) = (1UL << 3),
    /// Voicemail.
    INCallRecordTypeOptionVoicemail API_AVAILABLE(ios(11.0), watchos(4.0)) = (1UL << 4),
    /// Ringing.
    INCallRecordTypeOptionRinging API_AVAILABLE(ios(13.0), watchos(6.0)) = (1UL << 5),
    /// In progress.
    INCallRecordTypeOptionInProgress API_AVAILABLE(ios(13.0), watchos(6.0)) = (1UL << 6),
    /// On hold.
    INCallRecordTypeOptionOnHold API_AVAILABLE(ios(13.0), watchos(6.0)) = (1UL << 7)
};

#ifdef __cplusplus
}
#endif
