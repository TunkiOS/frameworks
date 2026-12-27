#pragma once
#include <os/availability.h>
#include <CarbonCore/MixedMode.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kCollectionDontWantTag = 0,
    kCollectionDontWantId = 0,
    kCollectionDontWantSize = 0,
    kCollectionDontWantAttributes = 0,
    kCollectionDontWantIndex = 0,
    kCollectionDontWantData = 0
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kCollectionNoAttributes = 0,
    kCollectionAllAttributes = (int)4294967295U,
    kCollectionUserAttributes = 65535,
    kCollectionDefaultAttributes = 1073741824
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kCollectionUser0Bit = 0,
    kCollectionUser1Bit = 1,
    kCollectionUser2Bit = 2,
    kCollectionUser3Bit = 3,
    kCollectionUser4Bit = 4,
    kCollectionUser5Bit = 5,
    kCollectionUser6Bit = 6,
    kCollectionUser7Bit = 7,
    kCollectionUser8Bit = 8,
    kCollectionUser9Bit = 9,
    kCollectionUser10Bit = 10,
    kCollectionUser11Bit = 11,
    kCollectionUser12Bit = 12,
    kCollectionUser13Bit = 13,
    kCollectionUser14Bit = 14,
    kCollectionUser15Bit = 15,
    kCollectionReserved0Bit = 16,
    kCollectionReserved1Bit = 17,
    kCollectionReserved2Bit = 18,
    kCollectionReserved3Bit = 19,
    kCollectionReserved4Bit = 20,
    kCollectionReserved5Bit = 21,
    kCollectionReserved6Bit = 22,
    kCollectionReserved7Bit = 23,
    kCollectionReserved8Bit = 24,
    kCollectionReserved9Bit = 25,
    kCollectionReserved10Bit = 26,
    kCollectionReserved11Bit = 27,
    kCollectionReserved12Bit = 28,
    kCollectionReserved13Bit = 29,
    kCollectionPersistenceBit = 30,
    kCollectionLockBit = 31
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kCollectionUser0Mask = 1UL << kCollectionUser0Bit,
    kCollectionUser1Mask = 1UL << kCollectionUser1Bit,
    kCollectionUser2Mask = 1UL << kCollectionUser2Bit,
    kCollectionUser3Mask = 1UL << kCollectionUser3Bit,
    kCollectionUser4Mask = 1UL << kCollectionUser4Bit,
    kCollectionUser5Mask = 1UL << kCollectionUser5Bit,
    kCollectionUser6Mask = 1UL << kCollectionUser6Bit,
    kCollectionUser7Mask = 1UL << kCollectionUser7Bit,
    kCollectionUser8Mask = 1UL << kCollectionUser8Bit,
    kCollectionUser9Mask = 1UL << kCollectionUser9Bit,
    kCollectionUser10Mask = 1UL << kCollectionUser10Bit,
    kCollectionUser11Mask = 1UL << kCollectionUser11Bit,
    kCollectionUser12Mask = 1UL << kCollectionUser12Bit,
    kCollectionUser13Mask = 1UL << kCollectionUser13Bit,
    kCollectionUser14Mask = 1UL << kCollectionUser14Bit,
    kCollectionUser15Mask = 1UL << kCollectionUser15Bit,
    kCollectionReserved0Mask = 1UL << kCollectionReserved0Bit,
    kCollectionReserved1Mask = 1UL << kCollectionReserved1Bit,
    kCollectionReserved2Mask = 1UL << kCollectionReserved2Bit,
    kCollectionReserved3Mask = 1UL << kCollectionReserved3Bit,
    kCollectionReserved4Mask = 1UL << kCollectionReserved4Bit,
    kCollectionReserved5Mask = 1UL << kCollectionReserved5Bit,
    kCollectionReserved6Mask = 1UL << kCollectionReserved6Bit,
    kCollectionReserved7Mask = 1UL << kCollectionReserved7Bit,
    kCollectionReserved8Mask = 1UL << kCollectionReserved8Bit,
    kCollectionReserved9Mask = 1UL << kCollectionReserved9Bit,
    kCollectionReserved10Mask = 1UL << kCollectionReserved10Bit,
    kCollectionReserved11Mask = 1UL << kCollectionReserved11Bit,
    kCollectionReserved12Mask = 1UL << kCollectionReserved12Bit,
    kCollectionReserved13Mask = 1UL << kCollectionReserved13Bit,
    kCollectionPersistenceMask = 1UL << kCollectionPersistenceBit,
    kCollectionLockMask = 1UL << kCollectionLockBit
};
struct OpaqueCollection;
/// A collection of tagged items. Swift sees it as __Collection: its own Collection is the protocol.
typedef struct OpaqueCollection *Collection __attribute__((swift_private));
typedef FourCharCode CollectionTag;
typedef OSErr (*CollectionFlattenProcPtr)(SInt32, void *, void *);
typedef OSErr (*CollectionExceptionProcPtr)(Collection, OSErr);
typedef CollectionFlattenProcPtr CollectionFlattenUPP;
typedef CollectionExceptionProcPtr CollectionExceptionUPP;
extern CollectionFlattenUPP NewCollectionFlattenUPP(CollectionFlattenProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern CollectionExceptionUPP NewCollectionExceptionUPP(CollectionExceptionProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeCollectionFlattenUPP(CollectionFlattenUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeCollectionExceptionUPP(CollectionExceptionUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr InvokeCollectionFlattenUPP(SInt32 size, void *data, void *refCon, CollectionFlattenUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr InvokeCollectionExceptionUPP(Collection c, OSErr status, CollectionExceptionUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Collection NewCollection(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeCollection(Collection c) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Collection CloneCollection(Collection c) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt32 CountCollectionOwners(Collection c) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus RetainCollection(Collection c) API_DEPRECATED("No longer supported.", macos(10.1, 10.8));
extern OSStatus ReleaseCollection(Collection c) API_DEPRECATED("No longer supported.", macos(10.1, 10.8));
extern ItemCount GetCollectionRetainCount(Collection c) API_DEPRECATED("No longer supported.", macos(10.1, 10.8));
extern Collection CopyCollection(Collection srcCollection, Collection dstCollection) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt32 GetCollectionDefaultAttributes(Collection c) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void SetCollectionDefaultAttributes(Collection c, SInt32 whichAttributes, SInt32 newAttributes) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt32 CountCollectionItems(Collection c) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr AddCollectionItem(Collection c, CollectionTag tag, SInt32 id, SInt32 itemSize, const void *itemData) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetCollectionItem(Collection c, CollectionTag tag, SInt32 id, SInt32 *itemSize, void *itemData) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr RemoveCollectionItem(Collection c, CollectionTag tag, SInt32 id) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr SetCollectionItemInfo(Collection c, CollectionTag tag, SInt32 id, SInt32 whichAttributes, SInt32 newAttributes) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetCollectionItemInfo(Collection c, CollectionTag tag, SInt32 id, SInt32 *itemIndex, SInt32 *itemSize, SInt32 *attributes) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr ReplaceIndexedCollectionItem(Collection c, SInt32 itemIndex, SInt32 itemSize, const void *itemData) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetIndexedCollectionItem(Collection c, SInt32 itemIndex, SInt32 *itemSize, void *itemData) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr RemoveIndexedCollectionItem(Collection c, SInt32 itemIndex) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr SetIndexedCollectionItemInfo(Collection c, SInt32 itemIndex, SInt32 whichAttributes, SInt32 newAttributes) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetIndexedCollectionItemInfo(Collection c, SInt32 itemIndex, CollectionTag *tag, SInt32 *id, SInt32 *itemSize, SInt32 *attributes) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Boolean CollectionTagExists(Collection c, CollectionTag tag) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt32 CountCollectionTags(Collection c) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetIndexedCollectionTag(Collection c, SInt32 tagIndex, CollectionTag *tag) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt32 CountTaggedCollectionItems(Collection c, CollectionTag tag) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetTaggedCollectionItem(Collection c, CollectionTag tag, SInt32 whichItem, SInt32 *itemSize, void *itemData) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetTaggedCollectionItemInfo(Collection c, CollectionTag tag, SInt32 whichItem, SInt32 *id, SInt32 *itemIndex, SInt32 *itemSize, SInt32 *attributes) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PurgeCollection(Collection c, SInt32 whichAttributes, SInt32 matchingAttributes) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void PurgeCollectionTag(Collection c, CollectionTag tag) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void EmptyCollection(Collection c) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FlattenCollection(Collection c, CollectionFlattenUPP flattenProc, void *refCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FlattenPartialCollection(Collection c, CollectionFlattenUPP flattenProc, void *refCon, SInt32 whichAttributes, SInt32 matchingAttributes) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr UnflattenCollection(Collection c, CollectionFlattenUPP flattenProc, void *refCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern CollectionExceptionUPP GetCollectionExceptionProc(Collection c) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void SetCollectionExceptionProc(Collection c, CollectionExceptionUPP exceptionProc) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Collection GetNewCollection(SInt16 collectionID) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr AddCollectionItemHdl(Collection aCollection, CollectionTag tag, SInt32 id, Handle itemData) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetCollectionItemHdl(Collection aCollection, CollectionTag tag, SInt32 id, Handle itemData) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr ReplaceIndexedCollectionItemHdl(Collection aCollection, SInt32 itemIndex, Handle itemData) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetIndexedCollectionItemHdl(Collection aCollection, SInt32 itemIndex, Handle itemData) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FlattenCollectionToHdl(Collection aCollection, Handle flattened) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr UnflattenCollectionFromHdl(Collection aCollection, Handle flattened) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

#ifdef __cplusplus
}
#endif
