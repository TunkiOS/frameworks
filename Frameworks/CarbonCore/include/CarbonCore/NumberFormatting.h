#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct NumFormatString {
    UInt8 fLength;
    UInt8 fVersion;
    char data[254];
};
typedef struct NumFormatString NumFormatString;
typedef NumFormatString NumFormatStringRec;
typedef short FormatStatus;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    fVNumber = 0
};
typedef SInt8 FormatClass;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    fPositive = 0,
    fNegative = 1,
    fZero = 2
};
typedef SInt8 FormatResultType;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    fFormatOK = 0,
    fBestGuess = 1,
    fOutOfSynch = 2,
    fSpuriousChars = 3,
    fMissingDelimiter = 4,
    fExtraDecimal = 5,
    fMissingLiteral = 6,
    fExtraExp = 7,
    fFormatOverflow = 8,
    fFormStrIsNAN = 9,
    fBadPartsTable = 10,
    fExtraPercent = 11,
    fExtraSeparator = 12,
    fEmptyFormatString = 13
};

struct FVector {
    short start;
    short length;
};
typedef struct FVector FVector;
typedef FVector TripleInt[3];
extern void numtostring(long theNum, char *theString) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));

#ifdef __cplusplus
}
#endif
