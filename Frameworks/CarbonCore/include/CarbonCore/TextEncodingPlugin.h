#pragma once
#include <os/availability.h>
#include <Availability.h>

#define kTECMacOSXDispatchTableNameString "ConverterPluginGetPluginDispatchTable"

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kTECAvailableEncodingsResType = 'cven',
    kTECAvailableSniffersResType = 'cvsf',
    kTECSubTextEncodingsResType = 'cvsb',
    kTECConversionInfoResType = 'cvif',
    kTECMailEncodingsResType = 'cvml',
    kTECWebEncodingsResType = 'cvwb',
    kTECInternetNamesResType = 'cvmm'
};

enum {
    kTECPluginType = 'ecpg',
    kTECPluginCreator = 'encv',
    kTECPluginOneToOne = 'otoo',
    kTECPluginOneToMany = 'otom',
    kTECPluginManyToOne = 'mtoo',
    kTECPluginSniffObj = 'snif'
};

enum {
    verUnspecified = 32767,
    kTECResourceID = 128
};
#ifndef __x86_64__

struct TextEncodingRec {
    UInt32 base;
    UInt32 variant;
    UInt32 format;
};
#else

#pragma pack(push, 2)
struct TextEncodingRec {
    UInt32 base;
    UInt32 variant;
    UInt32 format;
};
#pragma pack(pop)
#endif
typedef struct TextEncodingRec TextEncodingRec;
#ifndef __x86_64__

struct TECEncodingsListRec {
    UInt32 count;
    TextEncodingRec encodings;
};
#else

#pragma pack(push, 2)
struct TECEncodingsListRec {
    UInt32 count;
    TextEncodingRec encodings;
};
#pragma pack(pop)
#endif
typedef struct TECEncodingsListRec TECEncodingsListRec;
typedef TECEncodingsListRec *TECEncodingsListPtr;
typedef TECEncodingsListPtr *TECEncodingsListHandle;
#ifndef __x86_64__

struct TECSubTextEncodingRec {
    UInt32 offset;
    TextEncodingRec searchEncoding;
    UInt32 count;
    TextEncodingRec subEncodings;
};
#else

#pragma pack(push, 2)
struct TECSubTextEncodingRec {
    UInt32 offset;
    TextEncodingRec searchEncoding;
    UInt32 count;
    TextEncodingRec subEncodings;
};
#pragma pack(pop)
#endif
typedef struct TECSubTextEncodingRec TECSubTextEncodingRec;
#ifndef __x86_64__

struct TECSubTextEncodingsRec {
    UInt32 count;
    TECSubTextEncodingRec subTextEncodingRec;
};
#else

#pragma pack(push, 2)
struct TECSubTextEncodingsRec {
    UInt32 count;
    TECSubTextEncodingRec subTextEncodingRec;
};
#pragma pack(pop)
#endif
typedef struct TECSubTextEncodingsRec TECSubTextEncodingsRec;
typedef TECSubTextEncodingsRec *TECSubTextEncodingsPtr;
typedef TECSubTextEncodingsPtr *TECSubTextEncodingsHandle;
#ifndef __x86_64__

struct TECEncodingPairRec {
    TextEncodingRec source;
    TextEncodingRec dest;
};
#else

#pragma pack(push, 2)
struct TECEncodingPairRec {
    TextEncodingRec source;
    TextEncodingRec dest;
};
#pragma pack(pop)
#endif
typedef struct TECEncodingPairRec TECEncodingPairRec;
#ifndef __x86_64__

struct TECEncodingPairs {
    TECEncodingPairRec encodingPair;
    UInt32 flags;
    UInt32 speed;
};
#else

#pragma pack(push, 2)
struct TECEncodingPairs {
    TECEncodingPairRec encodingPair;
    UInt32 flags;
    UInt32 speed;
};
#pragma pack(pop)
#endif
typedef struct TECEncodingPairs TECEncodingPairs;
#ifndef __x86_64__

struct TECEncodingPairsRec {
    UInt32 count;
    TECEncodingPairs encodingPairs;
};
#else

#pragma pack(push, 2)
struct TECEncodingPairsRec {
    UInt32 count;
    TECEncodingPairs encodingPairs;
};
#pragma pack(pop)
#endif
typedef struct TECEncodingPairsRec TECEncodingPairsRec;
typedef TECEncodingPairsRec *TECEncodingPairsPtr;
typedef TECEncodingPairsPtr *TECEncodingPairsHandle;
#ifndef __x86_64__

struct TECLocaleListToEncodingListRec {
    UInt32 offset;
    UInt32 count;
    RegionCode locales;
};
#else

#pragma pack(push, 2)
struct TECLocaleListToEncodingListRec {
    UInt32 offset;
    UInt32 count;
    RegionCode locales;
};
#pragma pack(pop)
#endif
typedef struct TECLocaleListToEncodingListRec TECLocaleListToEncodingListRec;
typedef TECLocaleListToEncodingListRec *TECLocaleListToEncodingListPtr;
#ifndef __x86_64__

struct TECLocaleToEncodingsListRec {
    UInt32 count;
    TECLocaleListToEncodingListRec localeListToEncodingList;
};
#else

#pragma pack(push, 2)
struct TECLocaleToEncodingsListRec {
    UInt32 count;
    TECLocaleListToEncodingListRec localeListToEncodingList;
};
#pragma pack(pop)
#endif
typedef struct TECLocaleToEncodingsListRec TECLocaleToEncodingsListRec;
typedef TECLocaleToEncodingsListRec *TECLocaleToEncodingsListPtr;
typedef TECLocaleToEncodingsListPtr *TECLocaleToEncodingsListHandle;
#ifndef __x86_64__

struct TECInternetNameRec {
    UInt32 offset;
    TextEncodingRec searchEncoding;
    UInt8 encodingNameLength;
    UInt8 encodingName[1];
};
#else

#pragma pack(push, 2)
struct TECInternetNameRec {
    UInt32 offset;
    TextEncodingRec searchEncoding;
    UInt8 encodingNameLength;
    UInt8 encodingName[1];
};
#pragma pack(pop)
#endif
typedef struct TECInternetNameRec TECInternetNameRec;
#ifndef __x86_64__

struct TECInternetNamesRec {
    UInt32 count;
    TECInternetNameRec InternetNames;
};
#else

#pragma pack(push, 2)
struct TECInternetNamesRec {
    UInt32 count;
    TECInternetNameRec InternetNames;
};
#pragma pack(pop)
#endif
typedef struct TECInternetNamesRec TECInternetNamesRec;
typedef TECInternetNamesRec *TECInternetNamesPtr;
typedef TECInternetNamesPtr *TECInternetNamesHandle;
#ifndef __x86_64__

struct TECBufferContextRec {
    ConstTextPtr textInputBuffer;
    ConstTextPtr textInputBufferEnd;
    TextPtr textOutputBuffer;
    TextPtr textOutputBufferEnd;
    ConstTextEncodingRunPtr encodingInputBuffer;
    ConstTextEncodingRunPtr encodingInputBufferEnd;
    TextEncodingRunPtr encodingOutputBuffer;
    TextEncodingRunPtr encodingOutputBufferEnd;
};
#else

#pragma pack(push, 2)
struct TECBufferContextRec {
    ConstTextPtr textInputBuffer;
    ConstTextPtr textInputBufferEnd;
    TextPtr textOutputBuffer;
    TextPtr textOutputBufferEnd;
    ConstTextEncodingRunPtr encodingInputBuffer;
    ConstTextEncodingRunPtr encodingInputBufferEnd;
    TextEncodingRunPtr encodingOutputBuffer;
    TextEncodingRunPtr encodingOutputBufferEnd;
};
#pragma pack(pop)
#endif
typedef struct TECBufferContextRec TECBufferContextRec;
#ifndef __x86_64__

struct TECPluginStateRec {
    UInt8 state1;
    UInt8 state2;
    UInt8 state3;
    UInt8 state4;
    UInt32 longState1;
    UInt32 longState2;
    UInt32 longState3;
    UInt32 longState4;
};
#else

#pragma pack(push, 2)
struct TECPluginStateRec {
    UInt8 state1;
    UInt8 state2;
    UInt8 state3;
    UInt8 state4;
    UInt32 longState1;
    UInt32 longState2;
    UInt32 longState3;
    UInt32 longState4;
};
#pragma pack(pop)
#endif
typedef struct TECPluginStateRec TECPluginStateRec;
#ifndef __x86_64__

struct TECConverterContextRec {
    Ptr pluginRec;
    TextEncoding sourceEncoding;
    TextEncoding destEncoding;
    UInt32 reserved1;
    UInt32 reserved2;
    TECBufferContextRec bufferContext;
    URefCon contextRefCon;
    ProcPtr conversionProc;
    ProcPtr flushProc;
    ProcPtr clearContextInfoProc;
    UInt32 options1;
    UInt32 options2;
    TECPluginStateRec pluginState;
};
#else

#pragma pack(push, 2)
struct TECConverterContextRec {
    Ptr pluginRec;
    TextEncoding sourceEncoding;
    TextEncoding destEncoding;
    UInt32 reserved1;
    UInt32 reserved2;
    TECBufferContextRec bufferContext;
    URefCon contextRefCon;
    ProcPtr conversionProc;
    ProcPtr flushProc;
    ProcPtr clearContextInfoProc;
    UInt32 options1;
    UInt32 options2;
    TECPluginStateRec pluginState;
};
#pragma pack(pop)
#endif
typedef struct TECConverterContextRec TECConverterContextRec;
#ifndef __x86_64__

struct TECSnifferContextRec {
    Ptr pluginRec;
    TextEncoding encoding;
    ItemCount maxErrors;
    ItemCount maxFeatures;
    ConstTextPtr textInputBuffer;
    ConstTextPtr textInputBufferEnd;
    ItemCount numFeatures;
    ItemCount numErrors;
    URefCon contextRefCon;
    ProcPtr sniffProc;
    ProcPtr clearContextInfoProc;
    TECPluginStateRec pluginState;
};
#else

#pragma pack(push, 2)
struct TECSnifferContextRec {
    Ptr pluginRec;
    TextEncoding encoding;
    ItemCount maxErrors;
    ItemCount maxFeatures;
    ConstTextPtr textInputBuffer;
    ConstTextPtr textInputBufferEnd;
    ItemCount numFeatures;
    ItemCount numErrors;
    URefCon contextRefCon;
    ProcPtr sniffProc;
    ProcPtr clearContextInfoProc;
    TECPluginStateRec pluginState;
};
#pragma pack(pop)
#endif
typedef struct TECSnifferContextRec TECSnifferContextRec;
typedef OSStatus (*TECPluginNewEncodingConverterPtr)(TECObjectRef *, TECConverterContextRec *, TextEncoding, TextEncoding);
typedef OSStatus (*TECPluginClearContextInfoPtr)(TECObjectRef, TECConverterContextRec *);
typedef OSStatus (*TECPluginConvertTextEncodingPtr)(TECObjectRef, TECConverterContextRec *);
typedef OSStatus (*TECPluginFlushConversionPtr)(TECObjectRef, TECConverterContextRec *);
typedef OSStatus (*TECPluginDisposeEncodingConverterPtr)(TECObjectRef, TECConverterContextRec *);
typedef OSStatus (*TECPluginNewEncodingSnifferPtr)(TECSnifferObjectRef *, TECSnifferContextRec *, TextEncoding);
typedef OSStatus (*TECPluginClearSnifferContextInfoPtr)(TECSnifferObjectRef, TECSnifferContextRec *);
typedef OSStatus (*TECPluginSniffTextEncodingPtr)(TECSnifferObjectRef, TECSnifferContextRec *);
typedef OSStatus (*TECPluginDisposeEncodingSnifferPtr)(TECSnifferObjectRef, TECSnifferContextRec *);
typedef OSStatus (*TECPluginGetCountAvailableTextEncodingsPtr)(TextEncoding *, ItemCount, ItemCount *);
typedef OSStatus (*TECPluginGetCountAvailableTextEncodingPairsPtr)(TECConversionInfo *, ItemCount, ItemCount *);
typedef OSStatus (*TECPluginGetCountDestinationTextEncodingsPtr)(TextEncoding, TextEncoding *, ItemCount, ItemCount *);
typedef OSStatus (*TECPluginGetCountSubTextEncodingsPtr)(TextEncoding, TextEncoding *, ItemCount, ItemCount *);
typedef OSStatus (*TECPluginGetCountAvailableSniffersPtr)(TextEncoding *, ItemCount, ItemCount *);
typedef OSStatus (*TECPluginGetTextEncodingInternetNamePtr)(TextEncoding, unsigned char *);
typedef OSStatus (*TECPluginGetTextEncodingFromInternetNamePtr)(TextEncoding *, ConstStr255Param);
typedef OSStatus (*TECPluginGetCountWebEncodingsPtr)(TextEncoding *, ItemCount, ItemCount *);
typedef OSStatus (*TECPluginGetCountMailEncodingsPtr)(TextEncoding *, ItemCount, ItemCount *);

enum {
    kTECPluginDispatchTableVersion1 = 65536,
    kTECPluginDispatchTableVersion1_1 = 65537,
    kTECPluginDispatchTableVersion1_2 = 65538,
    kTECPluginDispatchTableCurrentVersion = kTECPluginDispatchTableVersion1_2
};
#ifndef __x86_64__

struct TECPluginDispatchTable {
    TECPluginVersion version;
    TECPluginVersion compatibleVersion;
    TECPluginSignature PluginID;
    TECPluginNewEncodingConverterPtr PluginNewEncodingConverter;
    TECPluginClearContextInfoPtr PluginClearContextInfo;
    TECPluginConvertTextEncodingPtr PluginConvertTextEncoding;
    TECPluginFlushConversionPtr PluginFlushConversion;
    TECPluginDisposeEncodingConverterPtr PluginDisposeEncodingConverter;
    TECPluginNewEncodingSnifferPtr PluginNewEncodingSniffer;
    TECPluginClearSnifferContextInfoPtr PluginClearSnifferContextInfo;
    TECPluginSniffTextEncodingPtr PluginSniffTextEncoding;
    TECPluginDisposeEncodingSnifferPtr PluginDisposeEncodingSniffer;
    TECPluginGetCountAvailableTextEncodingsPtr PluginGetCountAvailableTextEncodings;
    TECPluginGetCountAvailableTextEncodingPairsPtr PluginGetCountAvailableTextEncodingPairs;
    TECPluginGetCountDestinationTextEncodingsPtr PluginGetCountDestinationTextEncodings;
    TECPluginGetCountSubTextEncodingsPtr PluginGetCountSubTextEncodings;
    TECPluginGetCountAvailableSniffersPtr PluginGetCountAvailableSniffers;
    TECPluginGetCountWebEncodingsPtr PluginGetCountWebTextEncodings;
    TECPluginGetCountMailEncodingsPtr PluginGetCountMailTextEncodings;
    TECPluginGetTextEncodingInternetNamePtr PluginGetTextEncodingInternetName;
    TECPluginGetTextEncodingFromInternetNamePtr PluginGetTextEncodingFromInternetName;
};
#else

#pragma pack(push, 2)
struct TECPluginDispatchTable {
    TECPluginVersion version;
    TECPluginVersion compatibleVersion;
    TECPluginSignature PluginID;
    TECPluginNewEncodingConverterPtr PluginNewEncodingConverter;
    TECPluginClearContextInfoPtr PluginClearContextInfo;
    TECPluginConvertTextEncodingPtr PluginConvertTextEncoding;
    TECPluginFlushConversionPtr PluginFlushConversion;
    TECPluginDisposeEncodingConverterPtr PluginDisposeEncodingConverter;
    TECPluginNewEncodingSnifferPtr PluginNewEncodingSniffer;
    TECPluginClearSnifferContextInfoPtr PluginClearSnifferContextInfo;
    TECPluginSniffTextEncodingPtr PluginSniffTextEncoding;
    TECPluginDisposeEncodingSnifferPtr PluginDisposeEncodingSniffer;
    TECPluginGetCountAvailableTextEncodingsPtr PluginGetCountAvailableTextEncodings;
    TECPluginGetCountAvailableTextEncodingPairsPtr PluginGetCountAvailableTextEncodingPairs;
    TECPluginGetCountDestinationTextEncodingsPtr PluginGetCountDestinationTextEncodings;
    TECPluginGetCountSubTextEncodingsPtr PluginGetCountSubTextEncodings;
    TECPluginGetCountAvailableSniffersPtr PluginGetCountAvailableSniffers;
    TECPluginGetCountWebEncodingsPtr PluginGetCountWebTextEncodings;
    TECPluginGetCountMailEncodingsPtr PluginGetCountMailTextEncodings;
    TECPluginGetTextEncodingInternetNamePtr PluginGetTextEncodingInternetName;
    TECPluginGetTextEncodingFromInternetNamePtr PluginGetTextEncodingFromInternetName;
};
#pragma pack(pop)
#endif
typedef struct TECPluginDispatchTable TECPluginDispatchTable;
typedef TECPluginDispatchTable *(*TECPluginGetPluginDispatchTablePtr)(void);

#ifdef __cplusplus
}
#endif
