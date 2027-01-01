/// The Translation Manager: converting data between file and scrap types.
#ifndef __TRANSLATION__
#define __TRANSLATION__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/TranslationExtensions.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// The doc open method type.
typedef short DocOpenMethod;

/// Dom values.
enum {
    /// Dom: cannot.
    domCannot = 0,
    /// Dom: native.
    domNative = 1,
    /// Dom: translate first.
    domTranslateFirst = 2,
    /// Dom: wildcard.
    domWildcard = 3
};

/// The types block type.
typedef OSType TypesBlock[64];

/// A pointer to a types block.
typedef OSType *TypesBlockPtr;

/// Constants.
enum {
    /// Translation scrap progress dialog ID.
    kTranslationScrapProgressDialogID = -16555
};

/// The layout of a file translation spec.
struct FileTranslationSpec {
    /// Component signature.
    OSType componentSignature;
    /// Translation system info.
    const void *translationSystemInfo;
    /// Src.
    FileTypeSpec src;
    /// Dst.
    FileTypeSpec dst;
};

/// The file translation spec record.
typedef struct FileTranslationSpec FileTranslationSpec;

/// A pointer to a file translation spec array.
typedef FileTranslationSpec *FileTranslationSpecArrayPtr;

/// The file translation spec array handle type.
typedef FileTranslationSpecArrayPtr *FileTranslationSpecArrayHandle;

/// The callback signature for get scrap data.
typedef OSErr (*GetScrapDataProcPtr)(ScrapType requestedFormat, Handle dataH, void *srcDataGetterRefCon);

/// A universal procedure pointer to a get scrap data callback.
typedef GetScrapDataProcPtr GetScrapDataUPP;

/// Wraps a procedure as a get scrap data UPP.
extern GetScrapDataUPP NewGetScrapDataUPP(GetScrapDataProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_3;

/// Releases a get scrap data UPP.
extern void DisposeGetScrapDataUPP(GetScrapDataUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_3;

/// Calls the procedure that a get scrap data UPP wraps.
extern OSErr InvokeGetScrapDataUPP(ScrapType requestedFormat, Handle dataH, void *srcDataGetterRefCon, GetScrapDataUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_3;

/// Inline and macro forms of the get scrap data UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline GetScrapDataUPP NewGetScrapDataUPP(GetScrapDataProcPtr userRoutine) { return userRoutine; }
    inline void DisposeGetScrapDataUPP(GetScrapDataUPP) { }
    inline OSErr InvokeGetScrapDataUPP(ScrapType requestedFormat, Handle dataH, void *srcDataGetterRefCon, GetScrapDataUPP userUPP) { return (*userUPP)(requestedFormat, dataH, srcDataGetterRefCon); }
#else
    #define NewGetScrapDataUPP(userRoutine) ((GetScrapDataUPP)userRoutine)
    #define DisposeGetScrapDataUPP(userUPP)
    #define InvokeGetScrapDataUPP(requestedFormat, dataH, srcDataGetterRefCon, userUPP) (*userUPP)(requestedFormat, dataH, srcDataGetterRefCon)
#endif

/// The get scrap data type.
typedef GetScrapDataUPP GetScrapData;

#if !__LP64__

/// Lists the ways to translate a document into a type, and answers how many there are.
extern short GetFileTranslationPaths(const FSSpec *srcDocument, FileType dstDocType, unsigned short maxResultCount, FileTranslationSpecArrayPtr resultBuffer);

#endif /* !__LP64__ */

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __TRANSLATION__ */
