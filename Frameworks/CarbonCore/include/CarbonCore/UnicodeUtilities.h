#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFCharacterSet.h>
#include <Availability.h>
#include <os/availability.h>

typedef UInt16 UCKeyOutput;
typedef UInt16 UCKeyCharSeq;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kUCKeyOutputStateIndexMask = 16384,
    kUCKeyOutputSequenceIndexMask = 32768,
    kUCKeyOutputTestForIndexMask = 49152,
    kUCKeyOutputGetIndexMask = 16383
};

#pragma pack(push, 2)
struct UCKeyStateRecord {
    UCKeyCharSeq stateZeroCharData;
    UInt16 stateZeroNextState;
    UInt16 stateEntryCount;
    UInt16 stateEntryFormat;
    UInt32 stateEntryData[1];
};
#pragma pack(pop)
typedef struct UCKeyStateRecord UCKeyStateRecord;

enum {
    kUCKeyStateEntryTerminalFormat = 1,
    kUCKeyStateEntryRangeFormat = 2
};

struct UCKeyStateEntryTerminal {
    UInt16 curState;
    UCKeyCharSeq charData;
};
typedef struct UCKeyStateEntryTerminal UCKeyStateEntryTerminal;

struct UCKeyStateEntryRange {
    UInt16 curStateStart;
    UInt8 curStateRange;
    UInt8 deltaMultiplier;
    UCKeyCharSeq charData;
    UInt16 nextState;
};
typedef struct UCKeyStateEntryRange UCKeyStateEntryRange;

#pragma pack(push, 2)
struct UCKeyboardTypeHeader {
    UInt32 keyboardTypeFirst;
    UInt32 keyboardTypeLast;
    UInt32 keyModifiersToTableNumOffset;
    UInt32 keyToCharTableIndexOffset;
    UInt32 keyStateRecordsIndexOffset;
    UInt32 keyStateTerminatorsOffset;
    UInt32 keySequenceDataIndexOffset;
};
#pragma pack(pop)
typedef struct UCKeyboardTypeHeader UCKeyboardTypeHeader;

#pragma pack(push, 2)
struct UCKeyboardLayout {
    UInt16 keyLayoutHeaderFormat;
    UInt16 keyLayoutDataVersion;
    UInt32 keyLayoutFeatureInfoOffset;
    UInt32 keyboardTypeCount;
    UCKeyboardTypeHeader keyboardTypeList[1];
};
#pragma pack(pop)
typedef struct UCKeyboardLayout UCKeyboardLayout;

#pragma pack(push, 2)
struct UCKeyLayoutFeatureInfo {
    UInt16 keyLayoutFeatureInfoFormat;
    UInt16 reserved;
    UInt32 maxOutputStringLength;
};
#pragma pack(pop)
typedef struct UCKeyLayoutFeatureInfo UCKeyLayoutFeatureInfo;

#pragma pack(push, 2)
struct UCKeyModifiersToTableNum {
    UInt16 keyModifiersToTableNumFormat;
    UInt16 defaultTableNum;
    UInt32 modifiersCount;
    UInt8 tableNum[1];
};
#pragma pack(pop)
typedef struct UCKeyModifiersToTableNum UCKeyModifiersToTableNum;

#pragma pack(push, 2)
struct UCKeyToCharTableIndex {
    UInt16 keyToCharTableIndexFormat;
    UInt16 keyToCharTableSize;
    UInt32 keyToCharTableCount;
    UInt32 keyToCharTableOffsets[1];
};
#pragma pack(pop)
typedef struct UCKeyToCharTableIndex UCKeyToCharTableIndex;

#pragma pack(push, 2)
struct UCKeyStateRecordsIndex {
    UInt16 keyStateRecordsIndexFormat;
    UInt16 keyStateRecordCount;
    UInt32 keyStateRecordOffsets[1];
};
#pragma pack(pop)
typedef struct UCKeyStateRecordsIndex UCKeyStateRecordsIndex;

struct UCKeyStateTerminators {
    UInt16 keyStateTerminatorsFormat;
    UInt16 keyStateTerminatorCount;
    UCKeyCharSeq keyStateTerminators[1];
};
typedef struct UCKeyStateTerminators UCKeyStateTerminators;

struct UCKeySequenceDataIndex {
    UInt16 keySequenceDataIndexFormat;
    UInt16 charSequenceCount;
    UInt16 charSequenceOffsets[1];
};
typedef struct UCKeySequenceDataIndex UCKeySequenceDataIndex;

enum {
    kUCKeyLayoutHeaderFormat = 4098,
    kUCKeyLayoutFeatureInfoFormat = 8193,
    kUCKeyModifiersToTableNumFormat = 12289,
    kUCKeyToCharTableIndexFormat = 16385,
    kUCKeyStateRecordsIndexFormat = 20481,
    kUCKeyStateTerminatorsFormat = 24577,
    kUCKeySequenceDataIndexFormat = 28673
};

enum {
    kUCKeyActionDown = 0,
    kUCKeyActionUp = 1,
    kUCKeyActionAutoKey = 2,
    kUCKeyActionDisplay = 3
};

enum {
    kUCKeyTranslateNoDeadKeysBit = 0
};

enum {
    kUCKeyTranslateNoDeadKeysMask = 1L << kUCKeyTranslateNoDeadKeysBit
};

enum {
    kUnicodeCollationClass = 'ucol'
};
struct OpaqueCollatorRef;
typedef struct OpaqueCollatorRef *CollatorRef;
typedef UInt32 UCCollateOptions;

enum {
    kUCCollateComposeInsensitiveMask = 1L << 1,
    kUCCollateWidthInsensitiveMask = 1L << 2,
    kUCCollateCaseInsensitiveMask = 1L << 3,
    kUCCollateDiacritInsensitiveMask = 1L << 4,
    kUCCollatePunctuationSignificantMask = 1L << 15,
    kUCCollateDigitsOverrideMask = 1L << 16,
    kUCCollateDigitsAsNumberMask = 1L << 17
};

enum {
    kUCCollateStandardOptions = kUCCollateComposeInsensitiveMask | kUCCollateWidthInsensitiveMask
};

enum {
    kUCCollateTypeHFSExtended = 1
};

enum {
    kUCCollateTypeSourceMask = 255,
    kUCCollateTypeShiftBits = 24
};

enum {
    kUCCollateTypeMask = (UInt32)kUCCollateTypeSourceMask << kUCCollateTypeShiftBits
};
typedef UInt32 UCCollationValue;
struct OpaqueUCTypeSelectRef;
typedef struct OpaqueUCTypeSelectRef *UCTypeSelectRef;
typedef SInt32 UCTypeSelectCompareResult;
typedef UInt16 UCTSWalkDirection;

enum {
    kUCTSDirectionNext = 0,
    kUCTSDirectionPrevious = 1
};
typedef UInt16 UCTypeSelectOptions;

enum {
    kUCTSOptionsNoneMask = 0,
    kUCTSOptionsReleaseStringMask = 1,
    kUCTSOptionsDataIsOrderedMask = 2
};
typedef Boolean (*IndexToUCStringProcPtr)(UInt32, void *, void *, CFStringRef *, UCTypeSelectOptions *);
typedef IndexToUCStringProcPtr IndexToUCStringUPP;
extern IndexToUCStringUPP NewIndexToUCStringUPP(IndexToUCStringProcPtr userRoutine) API_AVAILABLE(macos(10.4));
extern void DisposeIndexToUCStringUPP(IndexToUCStringUPP userUPP) API_AVAILABLE(macos(10.4));
extern Boolean InvokeIndexToUCStringUPP(UInt32 index, void *listDataPtr, void *refcon, CFStringRef *outString, UCTypeSelectOptions *tsOptions, IndexToUCStringUPP userUPP) API_AVAILABLE(macos(10.4));

enum {
    kUCTypeSelectMaxListSize = (UInt32)4294967295U
};

enum {
    kUnicodeTextBreakClass = 'ubrk'
};
struct OpaqueTextBreakLocatorRef;
typedef struct OpaqueTextBreakLocatorRef *TextBreakLocatorRef;
typedef UInt32 UCTextBreakType;

enum {
    kUCTextBreakCharMask = 1L << 0,
    kUCTextBreakClusterMask = 1L << 2,
    kUCTextBreakWordMask = 1L << 4,
    kUCTextBreakLineMask = 1L << 6,
    kUCTextBreakParagraphMask = 1L << 8
};
typedef UInt32 UCTextBreakOptions;

enum {
    kUCTextBreakLeadingEdgeMask = 1L << 0,
    kUCTextBreakGoBackwardsMask = 1L << 1,
    kUCTextBreakIterateMask = 1L << 2
};
extern OSStatus UCKeyTranslate(const UCKeyboardLayout *keyLayoutPtr, UInt16 virtualKeyCode, UInt16 keyAction, UInt32 modifierKeyState, UInt32 keyboardType, OptionBits keyTranslateOptions, UInt32 *deadKeyState, UniCharCount maxStringLength, UniCharCount *actualStringLength, UniChar unicodeString[]) API_AVAILABLE(macos(10.0));
extern OSStatus UCCreateCollator(LocaleRef locale, LocaleOperationVariant opVariant, UCCollateOptions options, CollatorRef *collatorRef) API_AVAILABLE(macos(10.0));
extern OSStatus UCGetCollationKey(CollatorRef collatorRef, const UniChar *textPtr, UniCharCount textLength, ItemCount maxKeySize, ItemCount *actualKeySize, UCCollationValue collationKey[]) API_AVAILABLE(macos(10.0));
extern OSStatus UCCompareCollationKeys(const UCCollationValue *key1Ptr, ItemCount key1Length, const UCCollationValue *key2Ptr, ItemCount key2Length, Boolean *equivalent, SInt32 *order) API_AVAILABLE(macos(10.0));
extern OSStatus UCCompareText(CollatorRef collatorRef, const UniChar *text1Ptr, UniCharCount text1Length, const UniChar *text2Ptr, UniCharCount text2Length, Boolean *equivalent, SInt32 *order) API_AVAILABLE(macos(10.0));
extern OSStatus UCDisposeCollator(CollatorRef *collatorRef) API_AVAILABLE(macos(10.0));
extern OSStatus UCCompareTextDefault(UCCollateOptions options, const UniChar *text1Ptr, UniCharCount text1Length, const UniChar *text2Ptr, UniCharCount text2Length, Boolean *equivalent, SInt32 *order) API_AVAILABLE(macos(10.0));
extern OSStatus UCCompareTextNoLocale(UCCollateOptions options, const UniChar *text1Ptr, UniCharCount text1Length, const UniChar *text2Ptr, UniCharCount text2Length, Boolean *equivalent, SInt32 *order) API_AVAILABLE(macos(10.0), ios(27.0));
extern OSStatus UCCreateTextBreakLocator(LocaleRef locale, LocaleOperationVariant opVariant, UCTextBreakType breakTypes, TextBreakLocatorRef *breakRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus UCFindTextBreak(TextBreakLocatorRef breakRef, UCTextBreakType breakType, UCTextBreakOptions options, const UniChar *textPtr, UniCharCount textLength, UniCharArrayOffset startOffset, UniCharArrayOffset *breakOffset) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus UCDisposeTextBreakLocator(TextBreakLocatorRef *breakRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus UCTypeSelectCreateSelector(LocaleRef locale, LocaleOperationVariant opVariant, UCCollateOptions options, UCTypeSelectRef *newSelector) API_AVAILABLE(macos(10.4));
extern OSStatus UCTypeSelectFlushSelectorData(UCTypeSelectRef ref) API_AVAILABLE(macos(10.4));
extern OSStatus UCTypeSelectReleaseSelector(UCTypeSelectRef *ref) API_AVAILABLE(macos(10.4));
extern Boolean UCTypeSelectWouldResetBuffer(UCTypeSelectRef inRef, CFStringRef inText, double inEventTime) API_AVAILABLE(macos(10.4));
extern OSStatus UCTypeSelectAddKeyToSelector(UCTypeSelectRef inRef, CFStringRef inText, double inEventTime, Boolean *updateFlag) API_AVAILABLE(macos(10.4));
extern OSStatus UCTypeSelectCompare(UCTypeSelectRef ref, CFStringRef inText, UCTypeSelectCompareResult *result) API_AVAILABLE(macos(10.4));
extern OSStatus UCTypeSelectFindItem(UCTypeSelectRef ref, UInt32 listSize, void *listDataPtr, void *refcon, IndexToUCStringUPP userUPP, UInt32 *closestItem) API_AVAILABLE(macos(10.4));
extern OSStatus UCTypeSelectWalkList(UCTypeSelectRef ref, CFStringRef currSelect, UCTSWalkDirection direction, UInt32 listSize, void *listDataPtr, void *refcon, IndexToUCStringUPP userUPP, UInt32 *closestItem) API_AVAILABLE(macos(10.4));

#ifdef __cplusplus
}
#endif
