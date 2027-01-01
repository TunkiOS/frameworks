/// Declarations of the lower frameworks' types that HIToolbox's own
/// declarations name, for platforms without Apple's SDK.
///
/// On Apple platforms these come from Core Services and Application
/// Services, and this header declares nothing. The layouts match the SDK's.
#ifndef __HITOOLBOXPORTABLETYPES__
#define __HITOOLBOXPORTABLETYPES__

#if !defined(__APPLE__)
#include <stdint.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>

#ifndef __has_feature
#define __has_feature(x) 0
#endif

/// Availability of a declaration on macOS, from AvailabilityMacros.h. They
/// describe macOS releases only, so they add nothing here except deprecation.
#define AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER
#define AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_3 __attribute__((deprecated))
#define AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4 __attribute__((deprecated))
#define AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5 __attribute__((deprecated))
#define AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_6 __attribute__((deprecated))
#define AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER
#define AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER
#define AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER
#define AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER
#define AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER
#define AVAILABLE_MAC_OS_X_VERSION_10_7_AND_LATER

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// The fixed type.
typedef SInt32 Fixed;
typedef SInt32 Fract;
typedef UInt8 *BytePtr;

/// A pointer to a.
typedef char *Ptr;

/// The handle type.
typedef Ptr *Handle;

/// The size type.
typedef long Size;

/// The byte count type.
typedef unsigned long ByteCount;

/// The option bits type.
typedef UInt32 OptionBits;

/// A length of time: milliseconds when positive, microseconds when negative.
typedef SInt32 Duration;

/// The item count type.
typedef unsigned long ItemCount;

/// The res type type.
typedef FourCharCode ResType;

/// The p ref con type.
typedef void *PRefCon;

/// The u ref con type.
typedef void *URefCon;

/// The s ref con type.
typedef void *SRefCon;

/// The str 63 type.
typedef unsigned char Str63[64];

/// The layout of a point.
struct Point {
    /// V.
    short v;
    /// H.
    short h;
};

/// The point record.
typedef struct Point Point;

/// The layout of a rect.
struct Rect {
    /// Top.
    short top;
    /// Left.
    short left;
    /// Bottom.
    short bottom;
    /// Right.
    short right;
};

/// The rect record.
typedef struct Rect Rect;

/// The style type.
typedef unsigned char Style;

/// The style field type.
typedef Style StyleField;

/// A style passed as an argument: a Style widened to a short.
typedef short StyleParameter;

struct OpaqueGrafPtr;

/// An opaque reference to a graf ptr.
typedef struct OpaqueGrafPtr *GrafPtr;

/// The c graf ptr type.
typedef GrafPtr CGrafPtr;

/// The g world ptr type.
typedef CGrafPtr GWorldPtr;

/// The layout of an RGB color.
struct RGBColor {
    /// Red.
    unsigned short red;
    /// Green.
    unsigned short green;
    /// Blue.
    unsigned short blue;
};

/// The RGB color record.
typedef struct RGBColor RGBColor;

/// The layout of a color spec.
struct ColorSpec {
    /// Value.
    short value;
    /// Rgb.
    RGBColor rgb;
};

/// The color spec record.
typedef struct ColorSpec ColorSpec;

/// The c spec array type.
typedef ColorSpec CSpecArray[1];

/// The layout of a color table.
struct ColorTable {
    /// Ct seed.
    SInt32 ctSeed;
    /// Ct flags.
    short ctFlags;
    /// Ct size.
    short ctSize;
    /// Ct table.
    CSpecArray ctTable;
};

/// The color table record.
typedef struct ColorTable ColorTable;

/// A pointer to a c tab.
typedef ColorTable *CTabPtr;

/// The c tab handle type.
typedef CTabPtr *CTabHandle;

/// The layout of a pix map.
struct PixMap {
    /// Base addr.
    Ptr baseAddr;
    /// Row bytes.
    short rowBytes;
    /// Bounds.
    Rect bounds;
    /// Pm version.
    short pmVersion;
    /// Pack type.
    short packType;
    /// Pack size.
    SInt32 packSize;
    /// H res.
    Fixed hRes;
    /// V res.
    Fixed vRes;
    /// Pixel type.
    short pixelType;
    /// Pixel size.
    short pixelSize;
    /// Cmp count.
    short cmpCount;
    /// Cmp size.
    short cmpSize;
    /// Pixel format.
    OSType pixelFormat;
    /// Pm table.
    CTabHandle pmTable;
    /// Pm ext.
    void *pmExt;
};

/// The pix map record.
typedef struct PixMap PixMap;

/// A pointer to a pix map.
typedef PixMap *PixMapPtr;

/// The pix map handle type.
typedef PixMapPtr *PixMapHandle;

#if !defined(__LP64__)
/// A black and white pattern of 8 by 8 pixels.
struct Pattern {
    /// Its rows, from the top.
    UInt8 pat[8];
};

/// The pattern record.
typedef struct Pattern Pattern;

#pragma pack(push, 2)
/// A pattern of pixels in color.
struct PixPat {
    /// What kind of pattern it is.
    short patType;
    /// The pattern's pixel map.
    PixMapHandle patMap;
    /// Its pixels.
    Handle patData;
    /// The pixels as expanded for a device.
    Handle patXData;
    /// Whether the expanded pixels are current.
    short patXValid;
    /// The pixel map of the expanded pixels.
    Handle patXMap;
    /// The pattern on a black and white port.
    Pattern pat1Data;
};
#pragma pack(pop)

/// The pixel pattern record.
typedef struct PixPat PixPat;

/// A pointer to a pixel pattern.
typedef PixPat *PixPatPtr;

/// A handle to a pixel pattern.
typedef PixPatPtr *PixPatHandle;
#endif

struct OpaqueRgnHandle;

/// An opaque reference to a rgn handle.
typedef struct OpaqueRgnHandle *RgnHandle;

/// The g device record.
typedef struct GDevice GDevice;

/// A pointer to a GD.
typedef GDevice *GDPtr;

/// The GD handle type.
typedef GDPtr *GDHandle;

/// The layout of a g device.
struct GDevice {
    /// Gd ref num.
    short gdRefNum;
    /// Gd ID.
    short gdID;
    /// Gd type.
    short gdType;
    /// Gd i table.
    Handle gdITable;
    /// Gd res pref.
    short gdResPref;
    /// Gd search proc.
    Handle gdSearchProc;
    /// Gd comp proc.
    Handle gdCompProc;
    /// Gd flags.
    short gdFlags;
    /// Gd p map.
    PixMapHandle gdPMap;
    /// Gd ref con.
    SInt32 gdRefCon;
    /// Gd next GD.
    GDHandle gdNextGD;
    /// Gd rect.
    Rect gdRect;
    /// Gd mode.
    SInt32 gdMode;
    /// Gd CC bytes.
    short gdCCBytes;
    /// Gd CC depth.
    short gdCCDepth;
    /// Gd CCX data.
    Handle gdCCXData;
    /// Gd CCX mask.
    Handle gdCCXMask;
    /// Gd ext.
    Handle gdExt;
};

/// The drag constraint type.
typedef UInt16 DragConstraint;

struct OpaqueWindowPtr;

/// An opaque reference to a window ptr.
typedef struct OpaqueWindowPtr *WindowPtr;

struct OpaqueDialogPtr;

/// An opaque reference to a dialog ptr.
typedef struct OpaqueDialogPtr *DialogPtr;

/// The window ref type.
typedef WindowPtr WindowRef;

/// The desc type type.
typedef ResType DescType;

struct OpaqueAEDataStorageType;

/// An opaque reference to an AE data storage type.
typedef struct OpaqueAEDataStorageType *AEDataStorageType;

/// The AE data storage type.
typedef AEDataStorageType *AEDataStorage;

// The Apple Event Manager's own header declares the same structure, under the same guard.
#ifndef __AEDESC_STRUCTURE__
#define __AEDESC_STRUCTURE__
/// The layout of an AE desc.
struct AEDesc {
    /// Descriptor type.
    DescType descriptorType;
    /// Data handle.
    AEDataStorage dataHandle;
};
#endif

/// The AE desc record.
typedef struct AEDesc AEDesc;

/// The AE desc list type.
typedef AEDesc AEDescList;

/// The AE record type.
typedef AEDescList AERecord;

/// The AE address desc type.
typedef AEDesc AEAddressDesc;

/// The apple event type.
typedef AERecord AppleEvent;

/// The AE transaction ID type.
typedef SInt32 AETransactionID;

/// The AE send priority type.
typedef SInt16 AESendPriority;

/// The AE send mode type.
typedef SInt32 AESendMode;

/// The callback signature for AE event handler.
typedef OSErr (*AEEventHandlerProcPtr)(const AppleEvent *theAppleEvent, AppleEvent *reply, SRefCon handlerRefcon);

/// A universal procedure pointer to an AE event handler callback.
typedef AEEventHandlerProcPtr AEEventHandlerUPP;

struct OpaqueCollection;

/// An opaque reference to a collection.
typedef struct OpaqueCollection *Collection;

struct OpaqueIconRef;

/// An opaque reference to an icon.
typedef struct OpaqueIconRef *IconRef;

/// How an icon is drawn: as it is, selected, disabled or labelled.
typedef SInt16 IconTransformType;

/// Seconds since the start of 1904, before or after it.
typedef SInt64 LongDateTime;

/// The layout of an FS spec.
struct FSSpec {
    /// Hidden.
    UInt8 hidden[70];
};

/// The FS spec record.
typedef struct FSSpec FSSpec;

/// The layout of a big endian u int 32.
struct BigEndianUInt32 {
    /// Big endian value.
    UInt32 bigEndianValue;
};

/// The big endian u int 32 record.
typedef struct BigEndianUInt32 BigEndianUInt32;

/// The layout of a q elem.
struct QElem {
    /// Q link.
    struct QElem *qLink;
    /// Q type.
    short qType;
    /// Q data.
    short qData[1];
};

/// The q elem record.
typedef struct QElem QElem;

/// A pointer to a q elem.
typedef QElem *QElemPtr;

/// The text encoding type.
typedef UInt32 TextEncoding;

/// A pointer to a uni char array.
typedef UniChar *UniCharArrayPtr;

/// The uni char array handle type.
typedef UniCharArrayPtr *UniCharArrayHandle;

/// The uni char array offset type.
typedef unsigned long UniCharArrayOffset;

struct __HIShape;

/// The HI shape ref type.
typedef const struct __HIShape *HIShapeRef;

struct __CTFont;

/// The CT font ref type.
typedef const struct __CTFont *CTFontRef;

/// The CT font UI font type type.
typedef uint32_t CTFontUIFontType;

struct __DCSDictionary;

/// The DCS dictionary ref type.
typedef const struct __DCSDictionary *DCSDictionaryRef;

struct OpaqueATSUStyle;

/// An opaque reference to an ATSU style.
typedef struct OpaqueATSUStyle *ATSUStyle;

/// The ATSU font feature type type.
typedef UInt16 ATSUFontFeatureType;

/// The ATSU font feature selector type.
typedef UInt16 ATSUFontFeatureSelector;

/// The ATSU font variation axis type.
typedef FourCharCode ATSUFontVariationAxis;

/// The ATSU font variation value type.
typedef Fixed ATSUFontVariationValue;

/// The layout of a component record.
struct ComponentRecord {
    /// Data.
    long data[1];
};

/// The component record record.
typedef struct ComponentRecord ComponentRecord;

/// The component type.
typedef ComponentRecord *Component;

/// The layout of a component instance record.
struct ComponentInstanceRecord {
    /// Data.
    long data[1];
};

/// The component instance record record.
typedef struct ComponentInstanceRecord ComponentInstanceRecord;

/// The component instance type.
typedef ComponentInstanceRecord *ComponentInstance;

/// The component result type.
typedef SInt32 ComponentResult;

/// The ATS font ref type.
typedef UInt32 ATSFontRef;

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

/// The 32-bit-only types, which 32-bit builds add.
#if !defined(__LP64__)
/// A process, as the Process Manager numbers it.
#pragma pack(push, 2)
struct ProcessSerialNumber {
    UInt32 highLongOfPSN;
    UInt32 lowLongOfPSN;
};
#pragma pack(pop)
typedef struct ProcessSerialNumber ProcessSerialNumber;
/// A pointer to a procedure of any kind.
typedef long (*ProcPtr)(void);
/// A procedure pointer, which is its own universal procedure pointer here.
typedef ProcPtr UniversalProcPtr;
/// A character passed to a call, widened to a short.
typedef short CharParameter;
/// Where text is cut to fit: truncEnd or truncMiddle.
typedef short TruncCode;
#include <HIToolbox/HIToolboxPortableTypes32.h>
/// The number the window server knows a window by.
typedef uint32_t CGWindowID;
/// A file system reference: the File Manager's record, opaque here.
struct FSRef {
    /// Hidden.
    UInt8 hidden[80];
};
/// The FS reference record.
typedef struct FSRef FSRef;
/// An alias record's header, which the Alias Manager follows with more.
struct AliasRecord {
    /// Hidden.
    UInt8 hidden[6];
};
/// The alias record.
typedef struct AliasRecord AliasRecord;
/// A pointer to an alias record.
typedef AliasRecord *AliasPtr;
/// A handle to an alias record.
typedef AliasPtr *AliasHandle;
/// The procedure DragGrayRgn calls while the mouse moves.
typedef void (*DragGrayRgnProcPtr)(void);
/// DragGrayRgnProcPtr's universal procedure pointer, the pointer itself.
typedef DragGrayRgnProcPtr DragGrayRgnUPP;
#endif

/// QD's functions that the 32-bit Window Manager calls, which the 32-bit QD
/// library exports: a window's port is a graphics world over the window's
/// buffer, whose visible region an update limits.
#if !defined(__LP64__)
#ifdef __cplusplus
extern "C" {
#endif
/// Makes a graphics world over memory the caller keeps.
extern short NewGWorldFromPtr(GWorldPtr *offscreenGWorld, UInt32 pixelFormat, const Rect *boundsRect,
                              CTabHandle cTable, GDHandle aGDevice, UInt32 flags, Ptr newBuffer, SInt32 rowBytes);
/// Makes a graphics world with memory of its own.
extern short NewGWorld(GWorldPtr *offscreenGWorld, short pixelDepth, const Rect *boundsRect, CTabHandle cTable,
                       GDHandle aGDevice, UInt32 flags);
/// Frees a graphics world.
extern void DisposeGWorld(GWorldPtr offscreenGWorld);
/// Makes a port the current port.
extern void SetPort(GrafPtr port);
/// A font family's number.
typedef SInt16 FMFontFamily;
/// A font's style, as QuickDraw's bits.
typedef SInt16 FMFontStyle;
/// A walk through the font families.
typedef struct FMFontFamilyIterator { UInt32 reserved[16]; } FMFontFamilyIterator;
/// A walk through a font family's fonts.
typedef struct FMFontFamilyInstanceIterator { UInt32 reserved[16]; } FMFontFamilyInstanceIterator;
/// Starts a walk through the font families, all of them with no filter.
extern OSStatus FMCreateFontFamilyIterator(const void *filter, void *refCon, OptionBits options, FMFontFamilyIterator *iterator);
/// Ends a walk through the font families.
extern OSStatus FMDisposeFontFamilyIterator(FMFontFamilyIterator *iterator);
/// Gets the next font family; an error after the last.
extern OSStatus FMGetNextFontFamily(FMFontFamilyIterator *iterator, FMFontFamily *family);
/// Starts a walk through a family's fonts.
extern OSStatus FMCreateFontFamilyInstanceIterator(FMFontFamily family, FMFontFamilyInstanceIterator *iterator);
/// Ends a walk through a family's fonts.
extern OSStatus FMDisposeFontFamilyInstanceIterator(FMFontFamilyInstanceIterator *iterator);
/// Gets a family's next font, its style and its size; an error after the last.
extern OSStatus FMGetNextFontFamilyInstance(FMFontFamilyInstanceIterator *iterator, UInt32 *font, FMFontStyle *style, SInt16 *size);
/// Gets a font family's name, a Pascal string.
extern OSStatus FMGetFontFamilyName(FMFontFamily family, unsigned char *name);
/// The font family with a name, or -1.
extern FMFontFamily FMGetFontFamilyFromName(const unsigned char *name);
/// A count that changes when the installed fonts do.
extern UInt32 FMGetGeneration(void);
/// Makes an empty region.
extern RgnHandle NewRgn(void);
/// Fills a region with a pattern in the port's colors.
extern void FillRgn(RgnHandle rgn, const Pattern *pat);
/// Fills a region with a pixel pattern.
extern void FillCRgn(RgnHandle rgn, PixPatHandle pp);
/// Makes a pixel pattern.
extern PixPatHandle NewPixPat(void);
/// Frees a pixel pattern NewPixPat made.
extern void DisposePixPat(PixPatHandle pp);
/// Copies one pixel pattern into another.
extern void CopyPixPat(PixPatHandle srcPP, PixPatHandle dstPP);
/// Makes a pixel pattern the port's background.
extern void BackPixPat(PixPatHandle pp);
/// Makes a region the rectangle given.
extern void RectRgn(RgnHandle rgn, const Rect *r);
/// Frees a region.
extern void DisposeRgn(RgnHandle rgn);
/// Copies a region's bounding rectangle, and answers the pointer given.
extern Rect *GetRegionBounds(RgnHandle region, Rect *bounds);
/// Whether a point is in a region.
extern Boolean PtInRgn(Point pt, RgnHandle rgn);
/// Makes a region empty.
extern void SetEmptyRgn(RgnHandle rgn);
/// Moves a region right and down by a distance.
extern void OffsetRgn(RgnHandle rgn, short dh, short dv);
/// Sets a region to the union of two others; any of the three may be the same.
extern void UnionRgn(RgnHandle srcRgnA, RgnHandle srcRgnB, RgnHandle dstRgn);
/// Sets a port's visible region to a copy of a region.
extern void SetPortVisibleRegion(CGrafPtr port, RgnHandle visRgn);
/// Copies the current port.
extern void GetPort(GrafPtr *port);
/// Moves the current port's pixels within a rectangle, and answers the part uncovered.
extern void ScrollRect(const Rect *r, short dh, short dv, RgnHandle updateRgn);
/// Makes one region a copy of another.
extern void CopyRgn(RgnHandle srcRgn, RgnHandle dstRgn);
/// The function QDRegionToRects calls with each of a region's rectangles.
typedef OSStatus (*RegionToRectsProcPtr)(UInt16 message, RgnHandle rgn, const Rect *rect, void *refCon);
/// RegionToRectsProcPtr's universal procedure pointer, the pointer itself.
typedef RegionToRectsProcPtr RegionToRectsUPP;
/// Calls a function with each of a region's rectangles, in an order.
extern OSStatus QDRegionToRects(RgnHandle rgn, SInt32 dir, RegionToRectsUPP proc, void *userData);
/// The main screen's device.
extern GDHandle GetMainDevice(void);
/// The current port's foreground and background colors, read and set.
extern void GetForeColor(RGBColor *color);
extern void GetBackColor(RGBColor *color);
extern void RGBForeColor(const RGBColor *color);
extern void RGBBackColor(const RGBColor *color);
/// Fills a rectangle with a pattern of the foreground and background.
extern void FillRect(const Rect *r, const Pattern *pat);
/// The current port's pen: back to normal, its pattern, size and mode.
extern void PenNormal(void);
extern void PenPat(const Pattern *pat);
extern void BackPat(const Pattern *pat);
extern void PenSize(short width, short height);
extern void PenMode(short mode);
extern Point *GetPortPenSize(CGrafPtr port, Point *penSize);
extern SInt32 GetPortPenMode(CGrafPtr port);
/// The current port's text settings, read from a port and set.
extern short GetPortTextFont(CGrafPtr port);
extern short GetPortTextFace(CGrafPtr port);
extern short GetPortTextSize(CGrafPtr port);
extern short GetPortTextMode(CGrafPtr port);
extern void TextFont(short font);
extern void TextFace(StyleParameter face);
extern void TextSize(short size);
extern void TextMode(short mode);
/// Converts a point from the current port's coordinates to global ones.
extern void LocalToGlobal(Point *pt);
/// Converts a point from global coordinates to the current port's local coordinates.
extern void GlobalToLocal(Point *pt);
/// A font's measurements: how far it rises above and falls below the
/// baseline, its widest character, and the space between lines.
struct FontInfo {
    short ascent;
    short descent;
    short widMax;
    short leading;
};
typedef struct FontInfo FontInfo;
/// The current port's font's measurements.
extern void GetFontInfo(FontInfo *info);
/// A character's width in the current port's font.
extern short CharWidth(short ch);
/// How wide bytes of text are in the current port's font.
extern short TextWidth(const void *textBuf, short firstByte, short byteCount);
/// Makes a region the intersection of two.
extern void SectRgn(RgnHandle srcRgnA, RgnHandle srcRgnB, RgnHandle dstRgn);
/// Moves a rectangle by a distance.
extern void OffsetRect(Rect *r, short dh, short dv);
/// Fills a rectangle with the current port's background.
extern void EraseRect(const Rect *r);
/// Inverts every pixel in a rectangle.
extern void InvertRect(const Rect *r);
/// Moves the current port's pen to a point.
extern void MoveTo(short h, short v);
/// Draws bytes of text at the pen, in the port's font.
extern void DrawText(const void *textBuf, short firstByte, short byteCount);
/// Sets the current port's clipping region to a rectangle.
extern void ClipRect(const Rect *r);
/// Moves the origin of the current port's coordinates.
extern void SetOrigin(short h, short v);
/// Copies the current port's clipping region.
extern void GetClip(RgnHandle rgn);
/// Sets the current port's clipping region to a copy of a region.
extern void SetClip(RgnHandle rgn);
#ifdef __cplusplus
}
#endif
#endif

/// CarbonCore's functions that the 32-bit managers call, which the 32-bit
/// CarbonCore library exports: windows made from resources read them there,
/// and controls of a program's own take their first values from collections.
#if !defined(__LP64__)
#ifdef __cplusplus
extern "C" {
#endif
/// A resource of a type and ID, from the files open; NULL when none has it.
extern Handle GetResource(ResType theType, short theID);
/// How many resources of a type the files open have.
extern short CountResources(ResType theType);
/// The resource at a place, from 1, among those of a type.
extern Handle GetIndResource(ResType theType, short itemIndex);
/// A resource's ID, type and name.
extern void GetResInfo(Handle theResource, short *theID, ResType *theType, Str255 name);
/// The last Resource Manager call's result.
extern short ResError(void);
/// The resource at a place, from 1, among those of a type in the current file alone.
extern Handle Get1IndResource(ResType theType, short itemIndex);
/// Makes a handle a resource of the current file.
extern void AddResource(Handle theData, ResType theType, short theID, ConstStr255Param name);
/// Takes a resource out of the current file; its handle stays.
extern void RemoveResource(Handle theResource);
/// Frees a resource's memory.
extern void ReleaseResource(Handle theResource);
/// The file that resources are looked for in first.
extern short CurResFile(void);
/// Makes an open file the one that resources are looked for in first.
extern void UseResFile(short refNum);
/// Writes a file's changed resources.
extern void UpdateResFile(short refNum);
/// Writes a file's changed resources and closes it.
extern void CloseResFile(short refNum);
/// Opens a file's resources; -1 if it has none.
extern short FSpOpenResFile(const FSSpec *spec, SInt8 permission);
/// Whether a file's resources are open, whether they are searched, and by which number.
extern Boolean FSpResourceFileAlreadyOpen(const FSSpec *resourceFile, Boolean *inChain, short *refNum);
/// Makes an empty file.
extern OSErr FSpCreate(const FSSpec *spec, OSType creator, OSType fileType, SInt16 scriptTag);
/// Sets an open fork's size.
extern OSErr SetEOF(short refNum, long logEOF);
/// Opens a file's data fork.
extern OSErr FSpOpenDF(const FSSpec *spec, SInt8 permission, short *refNum);
/// Closes an open fork.
extern OSErr FSClose(short refNum);
/// Reads from an open fork's mark on, and tells how many bytes were read.
extern OSErr FSRead(short refNum, long *count, void *buffPtr);
/// Writes at an open fork's mark, and tells how many bytes were written.
extern OSErr FSWrite(short refNum, long *count, const void *buffPtr);
/// An open fork's size.
extern OSErr GetEOF(short refNum, long *logEOF);
/// Where an open fork is read and written next.
extern OSErr GetFPos(short refNum, long *filePos);
/// A handle's size in bytes.
extern long GetHandleSize(Handle h);
/// A new relocatable block of a size, or NULL.
extern Handle NewHandle(long byteCount);
/// Gives a handle's block a new size.
extern void SetHandleSize(Handle h, long newSize);
/// Frees a handle and its block.
extern void DisposeHandle(Handle h);
/// Makes a copy of an Apple event descriptor, for its caller to dispose of.
extern OSErr AEDuplicateDesc(const AEDesc *theAEDesc, AEDesc *result);
/// Lets go of what an Apple event descriptor holds, and makes it a null descriptor.
extern OSErr AEDisposeDesc(AEDesc *theAEDesc);
/// Reads an attribute of an Apple event into a buffer, as a type asked for.
extern OSErr AEGetAttributePtr(const AppleEvent *theAppleEvent, FourCharCode theAEKeyword, FourCharCode desiredType, FourCharCode *typeCode, void *dataPtr, long maximumSize, long *actualSize);
/// Gives the handler installed for an Apple event's class and ID, and its reference constant.
extern OSErr AEGetEventHandler(FourCharCode theAEEventClass, FourCharCode theAEEventID, AEEventHandlerUPP *handler, SRefCon *handlerRefcon, Boolean isSysHandler);
/// Makes an Apple event descriptor of a type from a buffer's bytes.
extern OSErr AECreateDesc(DescType typeCode, const void *dataPtr, long dataSize, AEDesc *result);
/// Installs the handler for an Apple event's class and ID, in place of any there.
extern OSErr AEInstallEventHandler(FourCharCode theAEEventClass, FourCharCode theAEEventID, AEEventHandlerUPP handler, SRefCon handlerRefcon, Boolean isSysHandler);
/// Makes an Apple event of a class and ID for a target.
extern OSErr AECreateAppleEvent(FourCharCode theAEEventClass, FourCharCode theAEEventID, const AEAddressDesc *target, SInt16 returnID, AETransactionID transactionID, AppleEvent *result);
/// Sends an Apple event, and gives its reply.
extern OSStatus AESendMessage(const AppleEvent *event, AppleEvent *reply, AESendMode sendMode, long timeOutInTicks);
/// A new, empty collection.
extern Collection NewCollection(void);
/// Frees a collection and its items.
extern void DisposeCollection(Collection c);
/// Takes all the items out of a collection.
extern void EmptyCollection(Collection c);
/// The number of items in a collection.
extern SInt32 CountCollectionItems(Collection c);
/// Gets the data of the item at an index, from 1.
extern OSErr GetIndexedCollectionItem(Collection c, SInt32 itemIndex, SInt32 *itemSize, void *itemData);
/// Gets the tag, ID, size and attributes of the item at an index, from 1.
extern OSErr GetIndexedCollectionItemInfo(Collection c, SInt32 itemIndex, UInt32 *tag, SInt32 *id, SInt32 *itemSize, SInt32 *attributes);
/// Sets the bytes of the item with a tag and an ID, adding it if need be.
extern OSErr AddCollectionItem(Collection c, UInt32 tag, SInt32 id, SInt32 itemSize, const void *itemData);
/// Copies the bytes of a tag's item of an index from 1, or its size alone.
extern OSErr GetTaggedCollectionItem(Collection c, UInt32 tag, SInt32 whichItem, SInt32 *itemSize, void *itemData);
#ifdef __cplusplus
}
#endif
#endif

#endif /* !defined(__APPLE__) */

#endif /* __HITOOLBOXPORTABLETYPES__ */
