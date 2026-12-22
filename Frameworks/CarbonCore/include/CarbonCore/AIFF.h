#pragma once
#include <os/availability.h>
#include <stdint.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    AIFFID = 'AIFF',
    AIFCID = 'AIFC',
    FormatVersionID = 'FVER',
    CommonID = 'COMM',
    FORMID = 'FORM',
    SoundDataID = 'SSND',
    MarkerID = 'MARK',
    InstrumentID = 'INST',
    MIDIDataID = 'MIDI',
    AudioRecordingID = 'AESD',
    ApplicationSpecificID = 'APPL',
    CommentID = 'COMT',
    NameID = 'NAME',
    AuthorID = 'AUTH',
    CopyrightID = '(c) ',
    AnnotationID = 'ANNO'
};

enum {
    NoLooping = 0,
    ForwardLooping = 1,
    ForwardBackwardLooping = 2
};

enum {
    AIFCVersion1 = (uint32_t)2726318400U
};

#define NoneName "\pnot compressed"
#define ACE2to1Name "\pACE 2-to-1"
#define ACE8to3Name "\pACE 8-to-3"
#define MACE3to1Name "\pMACE 3-to-1"
#define MACE6to1Name "\pMACE 6-to-1"

enum {
    NoneType = 'NONE',
    ACE2Type = 'ACE2',
    ACE8Type = 'ACE8',
    MACE3Type = 'MAC3',
    MACE6Type = 'MAC6'
};
typedef SInt16 MarkerIdType;

#pragma pack(push, 2)
struct ChunkHeader {
    UInt32 ckID;
    SInt32 ckSize;
};
#pragma pack(pop)
typedef struct ChunkHeader ChunkHeader;

#pragma pack(push, 2)
struct ContainerChunk {
    UInt32 ckID;
    SInt32 ckSize;
    UInt32 formType;
};
#pragma pack(pop)
typedef struct ContainerChunk ContainerChunk;

#pragma pack(push, 2)
struct FormatVersionChunk {
    UInt32 ckID;
    SInt32 ckSize;
    UInt32 timestamp;
};
#pragma pack(pop)
typedef struct FormatVersionChunk FormatVersionChunk;
typedef FormatVersionChunk *FormatVersionChunkPtr;

#pragma pack(push, 2)
struct CommonChunk {
    UInt32 ckID;
    SInt32 ckSize;
    SInt16 numChannels;
    UInt32 numSampleFrames;
    SInt16 sampleSize;
    extended80 sampleRate;
};
#pragma pack(pop)
typedef struct CommonChunk CommonChunk;
typedef CommonChunk *CommonChunkPtr;

#pragma pack(push, 2)
struct ExtCommonChunk {
    UInt32 ckID;
    SInt32 ckSize;
    SInt16 numChannels;
    UInt32 numSampleFrames;
    SInt16 sampleSize;
    extended80 sampleRate;
    UInt32 compressionType;
    char compressionName[1];
};
#pragma pack(pop)
typedef struct ExtCommonChunk ExtCommonChunk;
typedef ExtCommonChunk *ExtCommonChunkPtr;

#pragma pack(push, 2)
struct SoundDataChunk {
    UInt32 ckID;
    SInt32 ckSize;
    UInt32 offset;
    UInt32 blockSize;
};
#pragma pack(pop)
typedef struct SoundDataChunk SoundDataChunk;
typedef SoundDataChunk *SoundDataChunkPtr;

#pragma pack(push, 2)
struct Marker {
    MarkerIdType id;
    UInt32 position;
    Str255 markerName;
};
#pragma pack(pop)
typedef struct Marker Marker;

#pragma pack(push, 2)
struct MarkerChunk {
    UInt32 ckID;
    SInt32 ckSize;
    UInt16 numMarkers;
    Marker Markers[1];
};
#pragma pack(pop)
typedef struct MarkerChunk MarkerChunk;
typedef MarkerChunk *MarkerChunkPtr;

struct AIFFLoop {
    SInt16 playMode;
    MarkerIdType beginLoop;
    MarkerIdType endLoop;
};
typedef struct AIFFLoop AIFFLoop;

#pragma pack(push, 2)
struct InstrumentChunk {
    UInt32 ckID;
    SInt32 ckSize;
    UInt8 baseFrequency;
    UInt8 detune;
    UInt8 lowFrequency;
    UInt8 highFrequency;
    UInt8 lowVelocity;
    UInt8 highVelocity;
    SInt16 gain;
    AIFFLoop sustainLoop;
    AIFFLoop releaseLoop;
};
#pragma pack(pop)
typedef struct InstrumentChunk InstrumentChunk;
typedef InstrumentChunk *InstrumentChunkPtr;

#pragma pack(push, 2)
struct MIDIDataChunk {
    UInt32 ckID;
    SInt32 ckSize;
    UInt8 MIDIdata[1];
};
#pragma pack(pop)
typedef struct MIDIDataChunk MIDIDataChunk;
typedef MIDIDataChunk *MIDIDataChunkPtr;

#pragma pack(push, 2)
struct AudioRecordingChunk {
    UInt32 ckID;
    SInt32 ckSize;
    UInt8 AESChannelStatus[24];
};
#pragma pack(pop)
typedef struct AudioRecordingChunk AudioRecordingChunk;
typedef AudioRecordingChunk *AudioRecordingChunkPtr;

#pragma pack(push, 2)
struct ApplicationSpecificChunk {
    UInt32 ckID;
    SInt32 ckSize;
    OSType applicationSignature;
    UInt8 data[1];
};
#pragma pack(pop)
typedef struct ApplicationSpecificChunk ApplicationSpecificChunk;
typedef ApplicationSpecificChunk *ApplicationSpecificChunkPtr;

#pragma pack(push, 2)
struct Comment {
    UInt32 timeStamp;
    MarkerIdType marker;
    UInt16 count;
    char text[1];
};
#pragma pack(pop)
typedef struct Comment Comment;

#pragma pack(push, 2)
struct CommentsChunk {
    UInt32 ckID;
    SInt32 ckSize;
    UInt16 numComments;
    Comment comments[1];
};
#pragma pack(pop)
typedef struct CommentsChunk CommentsChunk;
typedef CommentsChunk *CommentsChunkPtr;

#pragma pack(push, 2)
struct TextChunk {
    UInt32 ckID;
    SInt32 ckSize;
    char text[1];
};
#pragma pack(pop)
typedef struct TextChunk TextChunk;
typedef TextChunk *TextChunkPtr;

#ifdef __cplusplus
}
#endif
