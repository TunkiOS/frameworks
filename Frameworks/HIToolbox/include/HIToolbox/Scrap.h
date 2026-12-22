/// The Scrap Manager: the clipboard and other named scraps.
#ifndef __SCRAP__
#define __SCRAP__

#include <HIToolbox/HIToolboxDependencies.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// The scrap flavor type type.
typedef FourCharCode ScrapFlavorType;

/// Scrap flavor type values.
enum {
    /// Scrap flavor type: picture.
    kScrapFlavorTypePicture = 'PICT',
    /// Scrap flavor type: text.
    kScrapFlavorTypeText = 'TEXT',
    /// Scrap flavor type: text style.
    kScrapFlavorTypeTextStyle = 'styl',
    /// Scrap flavor type: movie.
    kScrapFlavorTypeMovie = 'moov',
    /// Scrap flavor type: sound.
    kScrapFlavorTypeSound = 'snd ',
    /// Scrap flavor type: unicode.
    kScrapFlavorTypeUnicode = 'utxt',
    /// Scrap flavor type: UTF 16 external.
    kScrapFlavorTypeUTF16External = 'ut16',
    /// Scrap flavor type: unicode style.
    kScrapFlavorTypeUnicodeStyle = 'ustl'
};

/// Constants.
enum {
    /// Scrap flavor size unknown.
    kScrapFlavorSizeUnknown = -1
};

/// Constants.
enum {
    /// Scrap reserved flavor type.
    kScrapReservedFlavorType = 'srft'
};

/// Scrap flavor mask values.
enum {
    /// Scrap flavor mask: none.
    kScrapFlavorMaskNone = 0x00000000,
    /// Scrap flavor mask: sender only.
    kScrapFlavorMaskSenderOnly = 0x00000001,
    /// Scrap flavor mask: translated.
    kScrapFlavorMaskTranslated = 0x00000002
};

/// The scrap flavor flags type.
typedef UInt32 ScrapFlavorFlags;

/// The layout of a scrap flavor info.
struct ScrapFlavorInfo {
    /// Flavor type.
    ScrapFlavorType flavorType;
    /// Flavor flags.
    ScrapFlavorFlags flavorFlags;
};

/// The scrap flavor info record.
typedef struct ScrapFlavorInfo ScrapFlavorInfo;

/// The opaque struct behind a scrap ref reference.
struct OpaqueScrapRef;

/// An opaque reference to a scrap.
typedef struct OpaqueScrapRef *ScrapRef;

/// Scrap ref none.
#define kScrapRefNone ((ScrapRef) NULL)

/// Scrap clipboard scrap.
#define kScrapClipboardScrap CFSTR ("com.apple.scrap.clipboard")

/// Scrap find scrap.
#define kScrapFindScrap CFSTR ("com.apple.scrap.find")

/// Scrap values.
enum {
    /// Scrap: get named scrap.
    kScrapGetNamedScrap = 0,
    /// Scrap: clear named scrap.
    kScrapClearNamedScrap = (1L << 0)
};

/// The callback signature for scrap promise keeper.
typedef OSStatus (*ScrapPromiseKeeperProcPtr)(ScrapRef scrap, ScrapFlavorType flavorType, void *userData);

/// A universal procedure pointer to a scrap promise keeper callback.
typedef ScrapPromiseKeeperProcPtr ScrapPromiseKeeperUPP;

/// Wraps a procedure as a scrap promise keeper UPP.
extern ScrapPromiseKeeperUPP NewScrapPromiseKeeperUPP(ScrapPromiseKeeperProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Releases a scrap promise keeper UPP.
extern void DisposeScrapPromiseKeeperUPP(ScrapPromiseKeeperUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Calls the procedure that a scrap promise keeper UPP wraps.
extern OSStatus InvokeScrapPromiseKeeperUPP(ScrapRef scrap, ScrapFlavorType flavorType, void *userData, ScrapPromiseKeeperUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Inline and macro forms of the scrap promise keeper UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ScrapPromiseKeeperUPP NewScrapPromiseKeeperUPP(ScrapPromiseKeeperProcPtr userRoutine) { return userRoutine; }
    inline void DisposeScrapPromiseKeeperUPP(ScrapPromiseKeeperUPP) { }
    inline OSStatus InvokeScrapPromiseKeeperUPP(ScrapRef scrap, ScrapFlavorType flavorType, void *userData, ScrapPromiseKeeperUPP userUPP) { return (*userUPP)(scrap, flavorType, userData); }
#else
    #define NewScrapPromiseKeeperUPP(userRoutine) ((ScrapPromiseKeeperUPP)userRoutine)
    #define DisposeScrapPromiseKeeperUPP(userUPP)
    #define InvokeScrapPromiseKeeperUPP(scrap, flavorType, userData, userUPP) (*userUPP)(scrap, flavorType, userData)
#endif

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __SCRAP__ */
