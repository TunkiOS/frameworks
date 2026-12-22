#import "Internal.h"

@implementation AVAudioBuffer {
@protected
    AVAudioFormat *_format;
    AudioBufferList *_list, *_mutableList;
}
- (void)dealloc {
    free(_list);
    free(_mutableList);
}
/// Makes the lists for a format's blocks of memory.
- (void)makeLists {
    UInt32 blocks = _format.interleaved ? 1 : _format.channelCount;
    size_t size = offsetof(AudioBufferList, mBuffers) + MAX(blocks, 1) * sizeof(AudioBuffer);
    _list = calloc(1, size);
    _mutableList = calloc(1, size);
    _list->mNumberBuffers = _mutableList->mNumberBuffers = blocks;
}
- (AVAudioFormat *)format { return _format; }
- (const AudioBufferList *)audioBufferList { return _list; }
- (AudioBufferList *)mutableAudioBufferList {
    if (!_list) return NULL;
    memcpy(_mutableList, _list, offsetof(AudioBufferList, mBuffers) + _list->mNumberBuffers * sizeof(AudioBuffer));
    return _mutableList;
}
- (id)copyWithZone:(NSZone *)zone { return [self mutableCopyWithZone:zone]; }
- (id)mutableCopyWithZone:(NSZone *)zone { return self; }
@end

@implementation AVAudioPCMBuffer {
    void *_memory, **_planes;
    void (^_deallocator)(const AudioBufferList *);
    AudioBufferList *_given;
    AVAudioFrameCount _capacity, _length;
}
- (void)dealloc {
    if (_deallocator) _deallocator(_given);
    free(_given);
    free(_memory);
    free(_planes);
}
/// Points a pointer for each channel at its first sample.
- (void)findPlanes {
    UInt32 channels = _format.channelCount, bytes = _format.streamDescription->mBitsPerChannel / 8;
    _planes = calloc(MAX(channels, 1), sizeof *_planes);
    for (UInt32 channel = 0; channel < channels; channel++) {
        _planes[channel] = _format.interleaved ? (char *)_list->mBuffers[0].mData + channel * bytes : _list->mBuffers[channel].mData;
    }
}
- (instancetype)initWithPCMFormat:(AVAudioFormat *)format frameCapacity:(AVAudioFrameCount)capacity {
    REQUIRE(format.streamDescription->mFormatID == kAudioFormatLinearPCM, @"isPCMFormat(fmt)");
    if (!(self = [super init])) return nil;
    _format = format;
    _capacity = capacity;
    [self makeLists];
    size_t size = (size_t)capacity * format.streamDescription->mBytesPerFrame;
    _memory = calloc(MAX(size * _list->mNumberBuffers, 16), 1);
    if (!_memory) return nil;
    for (UInt32 index = 0; index < _list->mNumberBuffers; index++) {
        _list->mBuffers[index] = (AudioBuffer){format.interleaved ? format.channelCount : 1, 0, (char *)_memory + index * size};
    }
    [self findPlanes];
    return self;
}
- (instancetype)initWithPCMFormat:(AVAudioFormat *)format bufferListNoCopy:(const AudioBufferList *)list deallocator:(void (^)(const AudioBufferList *))deallocator {
    REQUIRE(format.streamDescription->mFormatID == kAudioFormatLinearPCM, @"isPCMFormat(fmt)");
    UInt32 blocks = format.interleaved ? 1 : format.channelCount, frame = format.streamDescription->mBytesPerFrame;
    if (!list || list->mNumberBuffers != blocks || !blocks || !frame || !(self = [super init])) return nil;
    _format = format;
    [self makeLists];
    size_t size = offsetof(AudioBufferList, mBuffers) + blocks * sizeof(AudioBuffer);
    _given = malloc(size);
    memcpy(_given, list, size);
    memcpy(_list, list, size);
    _capacity = _length = list->mBuffers[0].mDataByteSize / frame;
    _deallocator = [deallocator copy];
    [self findPlanes];
    return self;
}

- (AVAudioFrameCount)frameCapacity { return _capacity; }
- (AVAudioFrameCount)frameLength { return _length; }
- (void)setFrameLength:(AVAudioFrameCount)length {
    REQUIRE(length <= _capacity, @"length <= _imp->_frameCapacity");
    _length = length;
    for (UInt32 index = 0; index < _list->mNumberBuffers; index++) _list->mBuffers[index].mDataByteSize = length * _format.streamDescription->mBytesPerFrame;
}
- (NSUInteger)stride { return _format.interleaved ? _format.channelCount : 1; }
- (void *)planesOf:(AVAudioCommonFormat)common { return _format.commonFormat == common ? _planes : NULL; }
- (float *const *)floatChannelData { return [self planesOf:AVAudioPCMFormatFloat32]; }
- (int16_t *const *)int16ChannelData { return [self planesOf:AVAudioPCMFormatInt16]; }
- (int32_t *const *)int32ChannelData { return [self planesOf:AVAudioPCMFormatInt32]; }

// QUIRK: a copy has room for as many frames as the original has bytes in each block of its memory. Observed on macOS 27: 400 for a
// capacity of 100 frames of 32-bit numbers. Test: "a copy's capacity".
- (id)mutableCopyWithZone:(NSZone *)zone {
    UInt32 frame = _format.streamDescription->mBytesPerFrame;
    AVAudioPCMBuffer *copy = [[AVAudioPCMBuffer alloc] initWithPCMFormat:_format frameCapacity:MAX(_capacity, _capacity * frame)];
    copy.frameLength = _length;
    for (UInt32 index = 0; index < _list->mNumberBuffers; index++) memcpy(copy.audioBufferList->mBuffers[index].mData, _list->mBuffers[index].mData, (size_t)_length * frame);
    return copy;
}
- (NSString *)description {
    UInt32 frame = _format.streamDescription->mBytesPerFrame;
    return [NSString stringWithFormat:@"<AVAudioPCMBuffer@%p: %u/%u bytes>", self, _length * frame, _capacity * frame];
}
@end

@implementation AVAudioCompressedBuffer {
    AVAudioPacketCount _capacity, _count;
    NSInteger _maximum;
    uint32_t _byteCapacity;
    void *_memory;
    AudioStreamPacketDescription *_packets;
    AudioStreamPacketDependencyDescription *_dependencies;
}
- (void)dealloc {
    free(_memory);
    free(_packets);
    free(_dependencies);
}
- (instancetype)initWithFormat:(AVAudioFormat *)format packetCapacity:(AVAudioPacketCount)capacity maximumPacketSize:(NSInteger)maximum {
    UInt32 kind = format.streamDescription->mFormatID;
    REQUIRE(kind != kAudioFormatLinearPCM && kind != kAudioFormatALaw && kind != kAudioFormatULaw,
            @"!(fmt.IsLinearPCM() || fmt.mFormatID == kAudioFormatALaw || fmt.mFormatID == kAudioFormatULaw)");
    REQUIRE(maximum != 0, @"maximumPacketSize != 0");
    if (!(self = [super init])) return nil;
    _format = format;
    _capacity = capacity;
    _maximum = maximum;
    _byteCapacity = (uint32_t)(capacity * maximum);
    _memory = calloc(MAX(_byteCapacity, 16), 1);
    // Packets that are all the same size need no description.
    if (!format.streamDescription->mBytesPerPacket) _packets = calloc(MAX(capacity, 1), sizeof *_packets);
    if (kind == kAudioFormatAPAC || kind == kAudioFormatMPEGD_USAC) _dependencies = calloc(MAX(capacity, 1), sizeof *_dependencies);
    [self makeLists];
    _list->mNumberBuffers = 1;
    _list->mBuffers[0] = (AudioBuffer){format.channelCount, 0, _memory};
    return self;
}
- (instancetype)initWithFormat:(AVAudioFormat *)format packetCapacity:(AVAudioPacketCount)capacity {
    return [self initWithFormat:format packetCapacity:capacity maximumPacketSize:format.streamDescription->mBytesPerPacket];
}
- (AVAudioPacketCount)packetCapacity { return _capacity; }
- (AVAudioPacketCount)packetCount { return _count; }
- (void)setPacketCount:(AVAudioPacketCount)count {
    REQUIRE(count <= _capacity, @"length <= _imp->_packetCapacity");
    _count = count;
    if (!_packets) self.byteLength = (uint32_t)(count * _maximum);
}
- (NSInteger)maximumPacketSize { return _maximum; }
- (void *)data { return _memory; }
- (uint32_t)byteCapacity { return _byteCapacity; }
- (uint32_t)byteLength { return _list->mBuffers[0].mDataByteSize; }
- (void)setByteLength:(uint32_t)length {
    REQUIRE(length <= _byteCapacity, @"length <= _imp->_byteCapacity");
    _list->mBuffers[0].mDataByteSize = length;
}
- (AudioStreamPacketDescription *)packetDescriptions { return _packets; }
- (AudioStreamPacketDependencyDescription *)packetDependencies { return _dependencies; }
- (id)mutableCopyWithZone:(NSZone *)zone {
    AVAudioCompressedBuffer *copy = [[AVAudioCompressedBuffer alloc] initWithFormat:_format packetCapacity:_capacity maximumPacketSize:_maximum];
    copy.packetCount = _count;
    copy.byteLength = self.byteLength;
    memcpy(copy->_memory, _memory, _byteCapacity);
    if (_packets) memcpy(copy->_packets, _packets, _capacity * sizeof *_packets);
    if (_dependencies) memcpy(copy->_dependencies, _dependencies, _capacity * sizeof *_dependencies);
    return copy;
}
- (NSString *)description { return [NSString stringWithFormat:@"<AVAudioCompressedBuffer@%p: %u/%u bytes>", self, self.byteLength, _byteCapacity]; }
@end
