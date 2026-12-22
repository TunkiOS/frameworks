#import <Foundation/Foundation.h>

/// The releases of the interface, for programs that check which one they build against.
#define QTKIT_VERSION_7_0 70000
#define QTKIT_VERSION_7_2 70200
#define QTKIT_VERSION_7_6_3 70603
#define QTKIT_VERSION_7_6_6 70606
#define QTKIT_VERSION_7_7 70700
#define QTKIT_VERSION_7_7_2 70702
#define QTKIT_VERSION_7_7_3 70703

/// The oldest release the program runs on, and the newest one it may use.
#ifndef QTKIT_VERSION_MIN_REQUIRED
#define QTKIT_VERSION_MIN_REQUIRED QTKIT_VERSION_7_7_3
#endif
#ifndef QTKIT_VERSION_MAX_ALLOWED
#define QTKIT_VERSION_MAX_ALLOWED QTKIT_VERSION_7_7_3
#endif

#ifdef __cplusplus
#define QTKIT_EXTERN extern "C" __attribute__((visibility("default")))
#else
#define QTKIT_EXTERN extern __attribute__((visibility("default")))
#endif

/// File types a movie is written as, by their four-character codes.
enum {
    kQTFileTypeAIFF = 'AIFF',
    kQTFileTypeAIFC = 'AIFC',
    kQTFileTypeDVC = 'dvc!',
    kQTFileTypeMIDI = 'Midi',
    kQTFileTypePicture = 'PICT',
    kQTFileTypeMovie = 'MooV',
    kQTFileTypeText = 'TEXT',
    kQTFileTypeWave = 'WAVE',
    kQTFileTypeSystemSevenSound = 'sfil',
    kQTFileTypeMuLaw = 'ULAW',
    kQTFileTypeAVI = 'VfW ',
    kQTFileTypeSoundDesignerII = 'Sd2f',
    kQTFileTypeAudioCDTrack = 'trak',
    kQTFileTypePICS = 'PICS',
    kQTFileTypeGIF = 'GIFf',
    kQTFileTypePNG = 'PNGf',
    kQTFileTypeTIFF = 'TIFF',
    kQTFileTypePhotoShop = '8BPS',
    kQTFileTypeSGIImage = '.SGI',
    kQTFileTypeBMP = 'BMPf',
    kQTFileTypeJPEG = 'JPEG',
    kQTFileTypeJFIF = 'JPEG',
    kQTFileTypeMacPaint = 'PNTG',
    kQTFileTypeTargaImage = 'TPIC',
    kQTFileTypeQuickDrawGXPicture = 'qdgx',
    kQTFileTypeQuickTimeImage = 'qtif',
    kQTFileType3DMF = '3DMF',
    kQTFileTypeFLC = 'FLC ',
    kQTFileTypeFlash = 'SWFL',
    kQTFileTypeFlashPix = 'FPix',
    kQTFileTypeMP4 = 'mpg4',
    kQTFileTypePDF = 'PDF ',
    kQTFileType3GPP = '3gpp',
    kQTFileTypeAMR = 'amr ',
    kQTFileTypeSDV = 'sdv ',
    kQTFileType3GP2 = '3gp2',
    kQTFileTypeAMC = 'amc ',
    kQTFileTypeJPEG2000 = 'jp2 ',
};

/// How much quality a codec keeps, from least to all.
enum {
    codecLosslessQuality = 1024,
    codecMaxQuality = 1023,
    codecMinQuality = 0,
    codecLowQuality = 256,
    codecNormalQuality = 512,
    codecHighQuality = 768,
};

/// How a track's picture combines with those below it.
enum {
    graphicsModeStraightAlpha = 256,
    graphicsModePreWhiteAlpha = 257,
    graphicsModePreBlackAlpha = 258,
    graphicsModeComposition = 259,
    graphicsModeStraightAlphaBlend = 260,
    graphicsModePreMulColorAlpha = 261,
    graphicsModePerComponentAlpha = 272,
};
