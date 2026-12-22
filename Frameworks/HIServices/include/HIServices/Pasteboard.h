#pragma once
#include <os/availability.h>
#include <CoreGraphics/CGGeometry.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) OpaquePasteboardRef;
typedef struct OpaquePasteboardRef *PasteboardRef;
typedef void *PasteboardItemID;

enum {
    badPasteboardSyncErr = -25130,
    badPasteboardIndexErr = -25131,
    badPasteboardItemErr = -25132,
    badPasteboardFlavorErr = -25133,
    duplicatePasteboardFlavorErr = -25134,
    notPasteboardOwnerErr = -25135,
    noPasteboardPromiseKeeperErr = -25136
};
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) PasteboardSyncFlags : OptionBits;
typedef enum PasteboardSyncFlags PasteboardSyncFlags;

enum PasteboardSyncFlags : OptionBits {
    kPasteboardModified = (1 << 0),
    kPasteboardClientIsOwner = (1 << 1)
};
#else
typedef OptionBits PasteboardSyncFlags;

enum {
    kPasteboardModified = (1 << 0),
    kPasteboardClientIsOwner = (1 << 1)
};
#endif

#define kPasteboardTypeFileURLPromise CFSTR("com.apple.pasteboard.promised-file-url")
#define kPasteboardTypeFilePromiseContent CFSTR("com.apple.pasteboard.promised-file-content-type")
#ifdef __OBJC__

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) PasteboardFlavorFlags : OptionBits;
typedef enum PasteboardFlavorFlags PasteboardFlavorFlags;

enum PasteboardFlavorFlags : OptionBits {
    kPasteboardFlavorNoFlags = 0,
    kPasteboardFlavorSenderOnly = (1 << 0),
    kPasteboardFlavorSenderTranslated = (1 << 1),
    kPasteboardFlavorNotSaved = (1 << 2),
    kPasteboardFlavorRequestOnly = (1 << 3),
    kPasteboardFlavorSystemTranslated = (1 << 8),
    kPasteboardFlavorPromised = (1 << 9)
};
#else
typedef OptionBits PasteboardFlavorFlags;

enum {
    kPasteboardFlavorNoFlags = 0,
    kPasteboardFlavorSenderOnly = (1 << 0),
    kPasteboardFlavorSenderTranslated = (1 << 1),
    kPasteboardFlavorNotSaved = (1 << 2),
    kPasteboardFlavorRequestOnly = (1 << 3),
    kPasteboardFlavorSystemTranslated = (1 << 8),
    kPasteboardFlavorPromised = (1 << 9)
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) PasteboardStandardLocation : OSType;
typedef enum PasteboardStandardLocation PasteboardStandardLocation;

enum PasteboardStandardLocation : OSType {
    kPasteboardStandardLocationTrash = 'trsh',
    kPasteboardStandardLocationUnknown = 'unkn'
};
#else
typedef OSType PasteboardStandardLocation;

enum {
    kPasteboardStandardLocationTrash = 'trsh',
    kPasteboardStandardLocationUnknown = 'unkn'
};
#endif
extern CFTypeID PasteboardGetTypeID(void) API_AVAILABLE(macos(10.3));

#define kPasteboardClipboard CFSTR("com.apple.pasteboard.clipboard")
#define kPasteboardFind CFSTR("com.apple.pasteboard.find")

extern OSStatus PasteboardCreate(CFStringRef _Nullable inName, PasteboardRef _Nullable *outPasteboard __attribute__((cf_returns_retained))) API_AVAILABLE(macos(10.3));
extern PasteboardSyncFlags PasteboardSynchronize(PasteboardRef _Nonnull inPasteboard) API_AVAILABLE(macos(10.3));
extern OSStatus PasteboardClear(PasteboardRef _Nonnull inPasteboard) API_AVAILABLE(macos(10.3));
extern OSStatus PasteboardCopyName(PasteboardRef _Nonnull inPasteboard, CFStringRef _Nullable *outName __attribute__((cf_returns_retained))) API_AVAILABLE(macos(10.4));
extern OSStatus PasteboardGetItemCount(PasteboardRef _Nonnull inPasteboard, ItemCount * _Nonnull outItemCount) API_AVAILABLE(macos(10.3));
extern OSStatus PasteboardGetItemIdentifier(PasteboardRef _Nonnull inPasteboard, CFIndex inIndex, PasteboardItemID _Nullable * _Nonnull outItem) API_AVAILABLE(macos(10.3));
extern OSStatus PasteboardCopyItemFlavors(PasteboardRef _Nonnull inPasteboard, PasteboardItemID _Nonnull inItem, CFArrayRef _Nullable *outFlavorTypes __attribute__((cf_returns_retained))) API_AVAILABLE(macos(10.3));
extern OSStatus PasteboardGetItemFlavorFlags(PasteboardRef _Nonnull inPasteboard, PasteboardItemID _Nonnull inItem, CFStringRef _Nonnull inFlavorType, PasteboardFlavorFlags * _Nonnull outFlags) API_AVAILABLE(macos(10.3));
extern OSStatus PasteboardCopyItemFlavorData(PasteboardRef _Nonnull inPasteboard, PasteboardItemID _Nonnull inItem, CFStringRef _Nonnull inFlavorType, CFDataRef _Nullable *outData __attribute__((cf_returns_retained))) API_AVAILABLE(macos(10.3));
extern OSStatus PasteboardPutItemFlavor(PasteboardRef _Nonnull inPasteboard, PasteboardItemID _Nonnull inItem, CFStringRef _Nonnull inFlavorType, CFDataRef _Nullable inData, PasteboardFlavorFlags inFlags) API_AVAILABLE(macos(10.3));
extern OSStatus PasteboardCopyPasteLocation(PasteboardRef _Nonnull inPasteboard, CFURLRef _Nullable *outPasteLocation __attribute__((cf_returns_retained))) API_AVAILABLE(macos(10.3));
extern OSStatus PasteboardSetPasteLocation(PasteboardRef _Nonnull inPasteboard, CFURLRef _Nonnull inPasteLocation) API_AVAILABLE(macos(10.3));
typedef OSStatus (*PasteboardPromiseKeeperProcPtr)(PasteboardRef _Nonnull, PasteboardItemID _Nonnull, CFStringRef _Nonnull, void * _Nullable);
extern OSStatus PasteboardSetPromiseKeeper(PasteboardRef _Nonnull inPasteboard, PasteboardPromiseKeeperProcPtr _Nonnull inPromiseKeeper, void * _Nullable inContext) API_AVAILABLE(macos(10.3));

#define kPasteboardResolveAllPromises (PasteboardRef)NULL

extern OSStatus PasteboardResolvePromises(PasteboardRef _Nonnull inPasteboard) API_AVAILABLE(macos(10.3));

#ifdef __cplusplus
}
#endif
