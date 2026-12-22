#import "Internal.h"
#import <objc/message.h>

/// Who hears of a command: a method of an object, which isn't kept, or a block.
HIDDEN @interface MPCommandTarget : NSObject {
    @package
    __weak id _target;
    SEL _action;
    MPRemoteCommandHandlerStatus (^_handler)(MPRemoteCommandEvent *event);
}
@end
@implementation MPCommandTarget
- (MPRemoteCommandHandlerStatus)send:(MPRemoteCommandEvent *)event {
    if (_handler) return _handler(event);
    id target = _target;
    NSMethodSignature *signature = [target methodSignatureForSelector:_action];
    if (!signature) return MPRemoteCommandHandlerStatusCommandFailed;
    // A method may leave out the event, the status or both.
    if (signature.methodReturnLength != sizeof(MPRemoteCommandHandlerStatus)) {
        ((void (*)(id, SEL, id))objc_msgSend)(target, _action, event);
        return MPRemoteCommandHandlerStatusSuccess;
    }
    return ((MPRemoteCommandHandlerStatus (*)(id, SEL, id))objc_msgSend)(target, _action, event);
}
@end

@implementation MPRemoteCommand {
    NSMutableArray<MPCommandTarget *> *_targets;
}
- (instancetype)initPrivately {
    if ((self = [super init])) _targets = [NSMutableArray new];
    return self;
}
- (instancetype)init { return [self initPrivately]; }
- (void)add:(MPCommandTarget *)target {
    @synchronized(self) { [_targets addObject:target]; }
    [MPRemoteCommandCenter listen];
}
- (void)addTarget:(id)target action:(SEL)action {
    MPCommandTarget *entry = [MPCommandTarget new];
    entry->_target = target;
    entry->_action = action;
    [self add:entry];
}
- (id)addTargetWithHandler:(MPRemoteCommandHandlerStatus (^)(MPRemoteCommandEvent *))handler {
    MPCommandTarget *entry = [MPCommandTarget new];
    entry->_handler = [handler copy];
    [self add:entry];
    return entry;
}
- (void)removeTarget:(id)target action:(SEL)action {
    @synchronized(self) {
        [_targets filterUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(MPCommandTarget *entry, NSDictionary *bindings) {
            if (entry->_handler) return entry != target && target;
            id object = entry->_target;
            return object && target && !(object == target && (!action || action == entry->_action));
        }]];
    }
}
/// Without a target, removes every one.
- (void)removeTarget:(id)target { [self removeTarget:target action:NULL]; }
- (BOOL)isHeard { @synchronized(self) { return self.enabled && _targets.count > 0; } }
- (BOOL)send:(MPRemoteCommandEvent *)event {
    NSArray<MPCommandTarget *> *targets;
    @synchronized(self) { targets = [_targets copy]; }
    BOOL isDone = NO;
    for (MPCommandTarget *target in targets) isDone = [target send:event] == MPRemoteCommandHandlerStatusSuccess || isDone;
    return isDone;
}
@end

@implementation MPSkipIntervalCommand
@end
@implementation MPFeedbackCommand
@end
@implementation MPRatingCommand
@end
@implementation MPChangePlaybackRateCommand
@end
@implementation MPChangePlaybackPositionCommand
@end
@implementation MPChangeShuffleModeCommand
@end
@implementation MPChangeRepeatModeCommand
@end

@implementation MPRemoteCommandCenter
@synthesize pauseCommand = _pauseCommand, playCommand = _playCommand, stopCommand = _stopCommand, togglePlayPauseCommand = _togglePlayPauseCommand;
@synthesize enableLanguageOptionCommand = _enableLanguageOptionCommand, disableLanguageOptionCommand = _disableLanguageOptionCommand;
@synthesize changePlaybackRateCommand = _changePlaybackRateCommand, changeRepeatModeCommand = _changeRepeatModeCommand;
@synthesize changeShuffleModeCommand = _changeShuffleModeCommand, nextTrackCommand = _nextTrackCommand, previousTrackCommand = _previousTrackCommand;
@synthesize skipForwardCommand = _skipForwardCommand, skipBackwardCommand = _skipBackwardCommand;
@synthesize seekForwardCommand = _seekForwardCommand, seekBackwardCommand = _seekBackwardCommand;
@synthesize changePlaybackPositionCommand = _changePlaybackPositionCommand, ratingCommand = _ratingCommand;
@synthesize likeCommand = _likeCommand, dislikeCommand = _dislikeCommand, bookmarkCommand = _bookmarkCommand;

+ (MPRemoteCommandCenter *)sharedCommandCenter {
    static MPRemoteCommandCenter *center;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ center = [[self alloc] initPrivately]; });
    return center;
}
- (instancetype)initPrivately {
    if ((self = [super init])) {
        _pauseCommand = [self command:MPRemoteCommand.class];
        _playCommand = [self command:MPRemoteCommand.class];
        _stopCommand = [self command:MPRemoteCommand.class];
        _togglePlayPauseCommand = [self command:MPRemoteCommand.class];
        _enableLanguageOptionCommand = [self command:MPRemoteCommand.class];
        _disableLanguageOptionCommand = [self command:MPRemoteCommand.class];
        _changePlaybackRateCommand = [self command:MPChangePlaybackRateCommand.class];
        _changeRepeatModeCommand = [self command:MPChangeRepeatModeCommand.class];
        _changeShuffleModeCommand = [self command:MPChangeShuffleModeCommand.class];
        _nextTrackCommand = [self command:MPRemoteCommand.class];
        _previousTrackCommand = [self command:MPRemoteCommand.class];
        _skipForwardCommand = [self command:MPSkipIntervalCommand.class];
        _skipBackwardCommand = [self command:MPSkipIntervalCommand.class];
        // QUIRK: a program that chooses no intervals gets ten seconds. Observed on macOS 27.0, and pinned by the public tests ("commands").
        _skipForwardCommand.preferredIntervals = _skipBackwardCommand.preferredIntervals = @[@10];
        _seekForwardCommand = [self command:MPRemoteCommand.class];
        _seekBackwardCommand = [self command:MPRemoteCommand.class];
        _changePlaybackPositionCommand = [self command:MPChangePlaybackPositionCommand.class];
        _ratingCommand = [self command:MPRatingCommand.class];
        _likeCommand = [self command:MPFeedbackCommand.class];
        _dislikeCommand = [self command:MPFeedbackCommand.class];
        _bookmarkCommand = [self command:MPFeedbackCommand.class];
    }
    return self;
}
- (id)command:(Class)class {
    MPRemoteCommand *command = [[class alloc] initPrivately];
    command.enabled = YES;
    return command;
}

/// Media keys are heard once a program has a target for a command.
+ (void)listen {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        MPRemoteCommandCenter *center = self.sharedCommandCenter;
        // In the order of the private module's commands.
        NSArray<MPRemoteCommand *> *commands = @[center.togglePlayPauseCommand, center.playCommand, center.pauseCommand,
                                                 center.stopCommand, center.nextTrackCommand, center.previousTrackCommand];
        MPListenForKeys(^NSUInteger {
            NSUInteger bits = 0;
            for (NSUInteger i = 0; i < commands.count; i++) if ([commands[i] isHeard]) bits |= 1ul << i;
            return bits;
        }, ^(MPKeyCommand key) {
            MPRemoteCommand *command = commands[(NSUInteger)key];
            [command send:[[MPRemoteCommandEvent alloc] initWithCommand:command]];
        });
    });
}
@end

@implementation MPRemoteCommandEvent
@synthesize command = _command, timestamp = _timestamp;
- (instancetype)initWithCommand:(MPRemoteCommand *)command {
    if ((self = [super init])) {
        _command = command;
        _timestamp = NSProcessInfo.processInfo.systemUptime;
    }
    return self;
}
// QUIRK: a program can't make an event. Observed on macOS 27.0, and pinned by the public tests ("commands").
- (instancetype)init {
    [NSException raise:NSGenericException format:@"Only MediaPlayer makes events of remote commands, such as %@.", self.class];
    return nil;
}
@end

// The events of commands that no media key sends, so that nothing makes them.
@implementation MPSkipIntervalCommandEvent
@end
@implementation MPSeekCommandEvent
@end
@implementation MPRatingCommandEvent
@end
@implementation MPChangePlaybackRateCommandEvent
@end
@implementation MPFeedbackCommandEvent
@end
@implementation MPChangeLanguageOptionCommandEvent
@end
@implementation MPChangePlaybackPositionCommandEvent
@end
@implementation MPChangeShuffleModeCommandEvent
@end
@implementation MPChangeRepeatModeCommandEvent
@end
