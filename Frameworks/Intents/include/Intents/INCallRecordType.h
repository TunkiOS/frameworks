#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INCallRecordType : NSInteger;
typedef enum INCallRecordType INCallRecordType;

/// The kinds of calls there were.
enum API_AVAILABLE(ios(10.0), macos(12.0), watchos(3.2)) API_UNAVAILABLE(tvos) INCallRecordType : NSInteger {
    /// It isn't known.
    INCallRecordTypeUnknown = 0,
    /// Outgoing.
    INCallRecordTypeOutgoing,
    /// Missed.
    INCallRecordTypeMissed,
    /// Received.
    INCallRecordTypeReceived,
    /// Latest.
    INCallRecordTypeLatest API_AVAILABLE(ios(11.0), watchos(4.0)),
    /// Voicemail.
    INCallRecordTypeVoicemail API_AVAILABLE(ios(11.0), watchos(4.0)),
    /// Ringing.
    INCallRecordTypeRinging API_AVAILABLE(ios(13.0), watchos(6.0)),
    /// In progress.
    INCallRecordTypeInProgress API_AVAILABLE(ios(13.0), watchos(6.0)),
    /// On hold.
    INCallRecordTypeOnHold API_AVAILABLE(ios(13.0), watchos(6.0))
};

#ifdef __cplusplus
}
#endif
