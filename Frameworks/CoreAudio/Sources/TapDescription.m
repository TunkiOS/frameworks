#import <CoreAudio/CATapDescription.h>

// The properties are the whole of it: the compiler writes their methods. What follows is what each way to make one starts out with.
//
// QUIRK: a new description is private and wants its processes back after they ended, its lists are empty and it has no name. Two descriptions
// are never equal. Seen with the system's library on macOS 27.0; `Tests/main.m` looks at each.
@implementation CATapDescription

- (instancetype)init {
    if ((self = [super init])) {
        _UUID = [NSUUID UUID];
        _processes = @[];
        _bundleIDs = @[];
        _privateTap = YES;
        _processRestoreEnabled = YES;
    }
    return self;
}

- (instancetype)initWithProcesses:(NSArray<NSNumber *> *)processes exclusive:(BOOL)exclusive mixdown:(BOOL)mixdown mono:(BOOL)mono {
    if ((self = [self init])) {
        _processes = [processes copy];
        _exclusive = exclusive;
        _mixdown = mixdown;
        _mono = mono;
    }
    return self;
}

- (instancetype)initStereoMixdownOfProcesses:(NSArray<NSNumber *> *)processes {
    return [self initWithProcesses:processes exclusive:NO mixdown:YES mono:NO];
}

- (instancetype)initStereoGlobalTapButExcludeProcesses:(NSArray<NSNumber *> *)processes {
    return [self initWithProcesses:processes exclusive:YES mixdown:YES mono:NO];
}

- (instancetype)initMonoMixdownOfProcesses:(NSArray<NSNumber *> *)processes {
    return [self initWithProcesses:processes exclusive:NO mixdown:YES mono:YES];
}

- (instancetype)initMonoGlobalTapButExcludeProcesses:(NSArray<NSNumber *> *)processes {
    return [self initWithProcesses:processes exclusive:YES mixdown:YES mono:YES];
}

- (instancetype)initWithProcesses:(NSArray<NSNumber *> *)processes andDeviceUID:(NSString *)deviceUID withStream:(NSInteger)stream {
    if ((self = [self initWithProcesses:processes exclusive:NO mixdown:NO mono:NO])) {
        _deviceUID = [deviceUID copy];
        _stream = @(stream);
    }
    return self;
}

- (instancetype)initExcludingProcesses:(NSArray<NSNumber *> *)processes andDeviceUID:(NSString *)deviceUID withStream:(NSInteger)stream {
    if ((self = [self initWithProcesses:processes andDeviceUID:deviceUID withStream:stream])) _exclusive = YES;
    return self;
}

@end
