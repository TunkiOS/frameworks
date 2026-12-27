#import "Values.h"
#import <CoreLocation/CoreLocation.h>
#include <strings.h>

// The intents that only iOS and Mac Catalyst have, and what they are about: media, calls of the earlier kinds, and shortcuts that
// are relevant at a time or place. On macOS programs can't name them,
// though the library has their classes.

@implementation INMediaItem

- (instancetype)initWithIdentifier:(NSString *)identifier title:(NSString *)title type:(INMediaItemType)type artwork:(INImage *)artwork artist:(NSString *)artist {
    if ((self = [super init])) {
        _identifier = [identifier copy];
        _title = [title copy];
        _type = type;
        _artwork = [artwork copy];
        _artist = [artist copy];
    }
    return self;
}

- (instancetype)initWithIdentifier:(NSString *)identifier title:(NSString *)title type:(INMediaItemType)type artwork:(INImage *)artwork {
    if ((self = [super init])) {
        _identifier = [identifier copy];
        _title = [title copy];
        _type = type;
        _artwork = [artwork copy];
    }
    return self;
}

IN_VALUE

@end

@implementation INMediaSearch

- (instancetype)initWithMediaType:(INMediaItemType)mediaType sortOrder:(INMediaSortOrder)sortOrder mediaName:(NSString *)mediaName artistName:(NSString *)artistName albumName:(NSString *)albumName genreNames:(NSArray<NSString *> *)genreNames moodNames:(NSArray<NSString *> *)moodNames releaseDate:(INDateComponentsRange *)releaseDate reference:(INMediaReference)reference mediaIdentifier:(NSString *)mediaIdentifier {
    if ((self = [super init])) {
        _mediaType = mediaType;
        _sortOrder = sortOrder;
        _mediaName = [mediaName copy];
        _artistName = [artistName copy];
        _albumName = [albumName copy];
        _genreNames = [genreNames copy];
        _moodNames = [moodNames copy];
        _releaseDate = [releaseDate copy];
        _reference = reference;
        _mediaIdentifier = [mediaIdentifier copy];
    }
    return self;
}

IN_VALUE

@end

@implementation INPlayMediaIntent

- (instancetype)initWithMediaItems:(NSArray<INMediaItem *> *)mediaItems mediaContainer:(INMediaItem *)mediaContainer playShuffled:(NSNumber *)playShuffled playbackRepeatMode:(INPlaybackRepeatMode)playbackRepeatMode resumePlayback:(NSNumber *)resumePlayback playbackQueueLocation:(INPlaybackQueueLocation)playbackQueueLocation playbackSpeed:(NSNumber *)playbackSpeed mediaSearch:(INMediaSearch *)mediaSearch {
    if ((self = [super init])) {
        _mediaItems = [mediaItems copy];
        _mediaContainer = [mediaContainer copy];
        _playShuffled = [playShuffled copy];
        _playbackRepeatMode = playbackRepeatMode;
        _resumePlayback = [resumePlayback copy];
        _playbackQueueLocation = playbackQueueLocation;
        _playbackSpeed = [playbackSpeed copy];
        _mediaSearch = [mediaSearch copy];
    }
    return self;
}

- (instancetype)initWithMediaItems:(NSArray<INMediaItem *> *)mediaItems mediaContainer:(INMediaItem *)mediaContainer playShuffled:(NSNumber *)playShuffled playbackRepeatMode:(INPlaybackRepeatMode)playbackRepeatMode resumePlayback:(NSNumber *)resumePlayback {
    if ((self = [super init])) {
        _mediaItems = [mediaItems copy];
        _mediaContainer = [mediaContainer copy];
        _playShuffled = [playShuffled copy];
        _playbackRepeatMode = playbackRepeatMode;
        _resumePlayback = [resumePlayback copy];
    }
    return self;
}

@end

@implementation INPlayMediaIntentResponse

IN_RESPONSE(INPlayMediaIntentResponseCode, INPlayMediaIntentResponseCodeFailureMaxStreamLimitReached)

@end

@implementation INSearchForMediaIntent

- (instancetype)initWithMediaItems:(NSArray<INMediaItem *> *)mediaItems mediaSearch:(INMediaSearch *)mediaSearch {
    if ((self = [super init])) {
        _mediaItems = [mediaItems copy];
        _mediaSearch = [mediaSearch copy];
    }
    return self;
}

@end

@implementation INSearchForMediaIntentResponse

IN_RESPONSE(INSearchForMediaIntentResponseCode, INSearchForMediaIntentResponseCodeFailureRequiringAppLaunch)

@end

@implementation INStartAudioCallIntent

- (instancetype)initWithDestinationType:(INCallDestinationType)destinationType contacts:(NSArray<INPerson *> *)contacts {
    if ((self = [super init])) {
        _destinationType = destinationType;
        _contacts = [contacts copy];
    }
    return self;
}

- (instancetype)initWithContacts:(NSArray<INPerson *> *)contacts {
    if ((self = [super init])) {
        _contacts = [contacts copy];
    }
    return self;
}

@end

@implementation INStartAudioCallIntentResponse

IN_RESPONSE(INStartAudioCallIntentResponseCode, INStartAudioCallIntentResponseCodeFailureNoValidNumber)

@end

@implementation INStartVideoCallIntent

- (instancetype)initWithContacts:(NSArray<INPerson *> *)contacts {
    if ((self = [super init])) {
        _contacts = [contacts copy];
    }
    return self;
}

@end

@implementation INStartVideoCallIntentResponse

IN_RESPONSE(INStartVideoCallIntentResponseCode, INStartVideoCallIntentResponseCodeFailureInvalidNumber)

@end

@implementation INSearchCallHistoryIntent

- (instancetype)initWithDateCreated:(INDateComponentsRange *)dateCreated recipient:(INPerson *)recipient callCapabilities:(INCallCapabilityOptions)callCapabilities callTypes:(INCallRecordTypeOptions)callTypes unseen:(NSNumber *)unseen {
    if ((self = [super init])) {
        _dateCreated = [dateCreated copy];
        _recipient = [recipient copy];
        _callCapabilities = callCapabilities;
        _callTypes = callTypes;
        _unseen = [unseen copy];
    }
    return self;
}

// Each kind of call has the bit before its number.
- (instancetype)initWithCallType:(INCallRecordType)callType dateCreated:(INDateComponentsRange *)dateCreated recipient:(INPerson *)recipient callCapabilities:(INCallCapabilityOptions)callCapabilities {
    INCallRecordTypeOptions callTypes = callType == INCallRecordTypeUnknown ? 0 : 1 << (callType - 1);
    return [self initWithDateCreated:dateCreated recipient:recipient callCapabilities:callCapabilities callTypes:callTypes unseen:nil];
}
- (INCallRecordType)callType { return ffsl((long)_callTypes); }

@end

@implementation INSearchCallHistoryIntentResponse

IN_RESPONSE(INSearchCallHistoryIntentResponseCode, INSearchCallHistoryIntentResponseCodeSuccess)

@end

@implementation INMediaDestination

+ (instancetype)libraryDestination {
    INMediaDestination *destination = [(NSObject *)[self alloc] init];
    destination->_mediaDestinationType = INMediaDestinationTypeLibrary;
    return destination;
}

+ (instancetype)playlistDestinationWithName:(NSString *)playlistName {
    INMediaDestination *destination = [(NSObject *)[self alloc] init];
    destination->_mediaDestinationType = INMediaDestinationTypePlaylist;
    destination->_playlistName = [playlistName copy];
    return destination;
}

IN_VALUE

@end

// Nobody suggests or predicts what to play next.
@implementation INUpcomingMediaManager

+ (INUpcomingMediaManager *)sharedManager {
    static INUpcomingMediaManager *manager;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ manager = [(NSObject *)[self alloc] init]; });
    return manager;
}

- (void)setSuggestedMediaIntents:(NSOrderedSet<INPlayMediaIntent *> *)intents {}
- (void)setPredictionMode:(INUpcomingMediaPredictionMode)mode forType:(INMediaItemType)type {}

@end

@implementation INRelevanceProvider

IN_VALUE

@end

@implementation INDateRelevanceProvider

- (instancetype)initWithStartDate:(NSDate *)startDate endDate:(NSDate *)endDate {
    if ((self = [(NSObject *)self init])) {
        _startDate = [startDate copy];
        _endDate = [endDate copy];
    }
    return self;
}

@end

@implementation INLocationRelevanceProvider

- (instancetype)initWithRegion:(CLRegion *)region {
    if ((self = [(NSObject *)self init])) _region = [region copy];
    return self;
}

@end

@implementation INDailyRoutineRelevanceProvider

- (instancetype)initWithSituation:(INDailyRoutineSituation)situation {
    if ((self = [(NSObject *)self init])) _situation = situation;
    return self;
}

@end

@implementation INDefaultCardTemplate

- (instancetype)initWithTitle:(NSString *)title {
    if ((self = [super init])) _title = [title copy];
    return self;
}

IN_CHANGING_VALUE

@end

@implementation INRelevantShortcut

- (instancetype)initWithShortcut:(INShortcut *)shortcut {
    if ((self = [super init])) {
        _shortcut = [shortcut copy];
        _relevanceProviders = @[];
    }
    return self;
}

IN_CHANGING_VALUE

@end

// Nobody shows relevant shortcuts, so they are taken and not kept.
@implementation INRelevantShortcutStore

+ (INRelevantShortcutStore *)defaultStore {
    static INRelevantShortcutStore *store;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ store = [(NSObject *)[self alloc] init]; });
    return store;
}

- (void)setRelevantShortcuts:(NSArray<INRelevantShortcut *> *)shortcuts completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ completionHandler(nil); });
}

@end

@implementation INSpatialEventTrigger

- (instancetype)initWithPlacemark:(CLPlacemark *)placemark event:(INSpatialEvent)event {
    if ((self = [super init])) {
        _placemark = [placemark copy];
        _event = event;
    }
    return self;
}

IN_VALUE

@end

@implementation INTemporalEventTrigger

- (instancetype)initWithDateComponentsRange:(INDateComponentsRange *)dateComponentsRange {
    if ((self = [super init])) _dateComponentsRange = [dateComponentsRange copy];
    return self;
}

IN_VALUE

@end

@implementation INTask

- (instancetype)initWithTitle:(INSpeakableString *)title status:(INTaskStatus)status taskType:(INTaskType)taskType spatialEventTrigger:(INSpatialEventTrigger *)spatialEventTrigger temporalEventTrigger:(INTemporalEventTrigger *)temporalEventTrigger createdDateComponents:(NSDateComponents *)createdDateComponents modifiedDateComponents:(NSDateComponents *)modifiedDateComponents identifier:(NSString *)identifier priority:(INTaskPriority)priority {
    if ((self = [super init])) {
        _title = [title copy];
        _status = status;
        _taskType = taskType;
        _priority = priority;
        _spatialEventTrigger = [spatialEventTrigger copy];
        _temporalEventTrigger = [temporalEventTrigger copy];
        _createdDateComponents = [createdDateComponents copy];
        _modifiedDateComponents = [modifiedDateComponents copy];
        _identifier = [identifier copy];
    }
    return self;
}
- (instancetype)initWithTitle:(INSpeakableString *)title status:(INTaskStatus)status taskType:(INTaskType)taskType spatialEventTrigger:(INSpatialEventTrigger *)spatialEventTrigger temporalEventTrigger:(INTemporalEventTrigger *)temporalEventTrigger createdDateComponents:(NSDateComponents *)createdDateComponents modifiedDateComponents:(NSDateComponents *)modifiedDateComponents identifier:(NSString *)identifier {
    return [self initWithTitle:title status:status taskType:taskType spatialEventTrigger:spatialEventTrigger temporalEventTrigger:temporalEventTrigger createdDateComponents:createdDateComponents modifiedDateComponents:modifiedDateComponents identifier:identifier priority:INTaskPriorityUnknown];
}

IN_VALUE

@end
