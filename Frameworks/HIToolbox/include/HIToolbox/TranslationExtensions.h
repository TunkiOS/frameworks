/// Translation extension components and their records.
#ifndef __TRANSLATIONEXTENSIONS__
#define __TRANSLATIONEXTENSIONS__

#include <HIToolbox/HIToolboxDependencies.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// Constants.
enum {
    /// Supports file translation.
    kSupportsFileTranslation = 1,
    /// Supports scrap translation.
    kSupportsScrapTranslation = 2,
    /// Translator can generate filename.
    kTranslatorCanGenerateFilename = 4
};

/// The file type type.
typedef OSType FileType;

/// The scrap type type.
typedef ResType ScrapType;

/// The translation attributes type.
typedef UInt32 TranslationAttributes;

/// Ta dst values.
enum {
    /// Ta dst: doc needs resource fork.
    taDstDocNeedsResourceFork = 1,
    /// Ta dst: is app translation.
    taDstIsAppTranslation = 2
};

/// The layout of a file type spec.
struct FileTypeSpec {
    /// Format.
    FileType format;
    /// Hint.
    long hint;
    /// Flags.
    TranslationAttributes flags;
    /// Cat info type.
    OSType catInfoType;
    /// Cat info creator.
    OSType catInfoCreator;
};

/// The file type spec record.
typedef struct FileTypeSpec FileTypeSpec;

/// The layout of a file translation list.
struct FileTranslationList {
    /// Mod date.
    unsigned long modDate;
    /// Group count.
    unsigned long groupCount;
};

/// The file translation list record.
typedef struct FileTranslationList FileTranslationList;

/// A pointer to a file translation list.
typedef FileTranslationList *FileTranslationListPtr;

/// The file translation list handle type.
typedef FileTranslationListPtr *FileTranslationListHandle;

/// The layout of a scrap type spec.
struct ScrapTypeSpec {
    /// Format.
    ScrapType format;
    /// Hint.
    long hint;
};

/// The scrap type spec record.
typedef struct ScrapTypeSpec ScrapTypeSpec;

/// The layout of a scrap translation list.
struct ScrapTranslationList {
    /// Mod date.
    unsigned long modDate;
    /// Group count.
    unsigned long groupCount;
};

/// The scrap translation list record.
typedef struct ScrapTranslationList ScrapTranslationList;

/// A pointer to a scrap translation list.
typedef ScrapTranslationList *ScrapTranslationListPtr;

/// The scrap translation list handle type.
typedef ScrapTranslationListPtr *ScrapTranslationListHandle;

/// The translation ref num type.
typedef long TranslationRefNum;

/// Translate values.
enum {
    /// Translate: get file translation list.
    kTranslateGetFileTranslationList = 0,
    /// Translate: identify file.
    kTranslateIdentifyFile = 1,
    /// Translate: translate file.
    kTranslateTranslateFile = 2,
    /// Translate: get translated filename.
    kTranslateGetTranslatedFilename = 3,
    /// Translate: get scrap translation list.
    kTranslateGetScrapTranslationList = 10,
    /// Translate: identify scrap.
    kTranslateIdentifyScrap = 11,
    /// Translate: translate scrap.
    kTranslateTranslateScrap = 12,
    /// Translate: get scrap translation list considering data.
    kTranslateGetScrapTranslationListConsideringData = 13
};

/// The callback signature for do get file translation list.
typedef ComponentResult (*DoGetFileTranslationListProcPtr)(ComponentInstance self, FileTranslationListHandle translationList);

/// The callback signature for do identify file.
typedef ComponentResult (*DoIdentifyFileProcPtr)(ComponentInstance self, const FSSpec *theDocument, FileType *docType);

/// The callback signature for do translate file.
typedef ComponentResult (*DoTranslateFileProcPtr)(ComponentInstance self, TranslationRefNum refNum, const FSSpec *sourceDocument, FileType srcType, long srcTypeHint, const FSSpec *dstDoc, FileType dstType, long dstTypeHint);

/// The callback signature for do get translated filename.
typedef ComponentResult (*DoGetTranslatedFilenameProcPtr)(ComponentInstance self, FileType dstType, long dstTypeHint, FSSpec *theDocument);

/// The callback signature for do get scrap translation list.
typedef ComponentResult (*DoGetScrapTranslationListProcPtr)(ComponentInstance self, ScrapTranslationListHandle list);

/// The callback signature for do identify scrap.
typedef ComponentResult (*DoIdentifyScrapProcPtr)(ComponentInstance self, const void *dataPtr, Size dataLength, ScrapType *dataFormat);

/// The callback signature for do translate scrap.
typedef ComponentResult (*DoTranslateScrapProcPtr)(ComponentInstance self, TranslationRefNum refNum, const void *srcDataPtr, Size srcDataLength, ScrapType srcType, long srcTypeHint, Handle dstData, ScrapType dstType, long dstTypeHint);

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __TRANSLATIONEXTENSIONS__ */
