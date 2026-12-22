// Placeholder bodies for what PrintCore declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <PrintCore/PrintCore.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"ColorSync\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "PrintCore: %s is not implemented\n", name);
    abort();
}

CGImageRef _Nullable PMCGImageCreateWithEPSDataProvider(CGDataProviderRef _Nullable epsDataProvider, CGImageRef _Nonnull epsPreview) { Stop(__func__); }
OSStatus PMCopyAvailablePPDs(PMPPDDomain domain, CFArrayRef _Nullable * _Nonnull ppds) { Stop(__func__); }
OSStatus PMCopyLocalizedPPD(CFURLRef _Nonnull ppd, CFURLRef _Nullable * _Nonnull localizedPPD) { Stop(__func__); }
OSStatus PMCopyPPDData(CFURLRef _Nonnull ppd, CFDataRef _Nullable * _Nonnull data) { Stop(__func__); }
OSStatus PMCopyPageFormat(PMPageFormat _Nonnull formatSrc, PMPageFormat _Nonnull formatDest) { Stop(__func__); }
OSStatus PMCopyPrintSettings(PMPrintSettings _Nonnull settingSrc, PMPrintSettings _Nonnull settingDest) { Stop(__func__); }
OSStatus PMCreateGenericPrinter(PMPrinter _Nullable * _Nonnull printer) { Stop(__func__); }
OSStatus PMCreatePageFormat(PMPageFormat _Nullable * _Nonnull pageFormat) { Stop(__func__); }
OSStatus PMCreatePageFormatWithPMPaper(PMPageFormat _Nullable * _Nonnull pageFormat, PMPaper _Nonnull paper) { Stop(__func__); }
OSStatus PMCreatePrintSettings(PMPrintSettings _Nullable * _Nonnull printSettings) { Stop(__func__); }
OSStatus PMCreateSession(PMPrintSession _Nullable * _Nonnull printSession) { Stop(__func__); }
OSStatus PMGetAdjustedPageRect(PMPageFormat _Nonnull pageFormat, PMRect * _Nonnull pageRect) { Stop(__func__); }
OSStatus PMGetAdjustedPaperRect(PMPageFormat _Nonnull pageFormat, PMRect * _Nonnull paperRect) { Stop(__func__); }
OSStatus PMGetCollate(PMPrintSettings _Nonnull printSettings, Boolean * _Nonnull collate) { Stop(__func__); }
OSStatus PMGetCopies(PMPrintSettings _Nonnull printSettings, UInt32 * _Nonnull copies) { Stop(__func__); }
OSStatus PMGetDuplex(PMPrintSettings _Nonnull printSettings, PMDuplexMode * _Nonnull duplexSetting) { Stop(__func__); }
OSStatus PMGetFirstPage(PMPrintSettings _Nonnull printSettings, UInt32 * _Nonnull first) { Stop(__func__); }
OSStatus PMGetLastPage(PMPrintSettings _Nonnull printSettings, UInt32 * _Nonnull last) { Stop(__func__); }
OSStatus PMGetOrientation(PMPageFormat _Nonnull pageFormat, PMOrientation * _Nonnull orientation) { Stop(__func__); }
OSStatus PMGetPageFormatExtendedData(PMPageFormat _Nonnull pageFormat, OSType dataID, UInt32 * _Nullable size, void * _Nullable extendedData) { Stop(__func__); }
OSStatus PMGetPageFormatPaper(PMPageFormat _Nonnull format, PMPaper _Nullable * _Nonnull paper) { Stop(__func__); }
OSStatus PMGetPageRange(PMPrintSettings _Nonnull printSettings, UInt32 * _Nonnull minPage, UInt32 * _Nonnull maxPage) { Stop(__func__); }
OSStatus PMGetScale(PMPageFormat _Nonnull pageFormat, double * _Nonnull scale) { Stop(__func__); }
OSStatus PMGetUnadjustedPageRect(PMPageFormat _Nonnull pageFormat, PMRect * _Nonnull pageRect) { Stop(__func__); }
OSStatus PMGetUnadjustedPaperRect(PMPageFormat _Nonnull pageFormat, PMRect * _Nonnull paperRect) { Stop(__func__); }
OSStatus PMPageFormatCreateDataRepresentation(PMPageFormat _Nonnull pageFormat, CFDataRef _Nullable * _Nonnull data, PMDataFormat format) { Stop(__func__); }
OSStatus PMPageFormatCreateWithDataRepresentation(CFDataRef _Nonnull data, PMPageFormat _Nullable * _Nonnull pageFormat) { Stop(__func__); }
OSStatus PMPageFormatGetPrinterID(PMPageFormat _Nonnull pageFormat, CFStringRef _Nullable * _Nonnull printerID) { Stop(__func__); }
OSStatus PMPaperCreateCustom(PMPrinter _Nullable printer, CFStringRef _Nullable id, CFStringRef _Nullable name, double width, double height, const PMPaperMargins * _Nonnull margins, PMPaper _Nullable * _Nonnull paperP) { Stop(__func__); }
OSStatus PMPaperCreateLocalizedName(PMPaper _Nonnull paper, PMPrinter _Nonnull printer, CFStringRef _Nullable * _Nonnull paperName) { Stop(__func__); }
OSStatus PMPaperGetHeight(PMPaper _Nonnull paper, double * _Nonnull paperHeight) { Stop(__func__); }
OSStatus PMPaperGetID(PMPaper _Nonnull paper, CFStringRef _Nullable * _Nonnull paperID) { Stop(__func__); }
OSStatus PMPaperGetMargins(PMPaper _Nonnull paper, PMPaperMargins * _Nonnull paperMargins) { Stop(__func__); }
OSStatus PMPaperGetPPDPaperName(PMPaper _Nonnull paper, CFStringRef _Nullable * _Nonnull paperName) { Stop(__func__); }
OSStatus PMPaperGetPrinterID(PMPaper _Nonnull paper, CFStringRef _Nullable * _Nonnull printerID) { Stop(__func__); }
OSStatus PMPaperGetWidth(PMPaper _Nonnull paper, double * _Nonnull paperWidth) { Stop(__func__); }
Boolean PMPaperIsCustom(PMPaper _Nonnull paper) { Stop(__func__); }
OSStatus PMPresetCopyName(PMPreset _Nonnull preset, CFStringRef _Nullable * _Nonnull name) { Stop(__func__); }
OSStatus PMPresetCreatePrintSettings(PMPreset _Nonnull preset, PMPrintSession _Nonnull session, PMPrintSettings _Nullable * _Nonnull printSettings) { Stop(__func__); }
OSStatus PMPresetGetAttributes(PMPreset _Nonnull preset, CFDictionaryRef _Nullable * _Nonnull attributes) { Stop(__func__); }
OSStatus PMPrintSettingsCopyAsDictionary(PMPrintSettings _Nonnull printSettings, CFDictionaryRef _Nullable * _Nonnull settingsDictionary) { Stop(__func__); }
OSStatus PMPrintSettingsCopyKeys(PMPrintSettings _Nonnull printSettings, CFArrayRef _Nullable * _Nonnull settingsKeys) { Stop(__func__); }
OSStatus PMPrintSettingsCreateDataRepresentation(PMPrintSettings _Nonnull printSettings, CFDataRef _Nullable * _Nonnull data, PMDataFormat format) { Stop(__func__); }
OSStatus PMPrintSettingsCreateWithDataRepresentation(CFDataRef _Nonnull data, PMPrintSettings _Nullable * _Nonnull printSettings) { Stop(__func__); }
OSStatus PMPrintSettingsGetJobName(PMPrintSettings _Nonnull printSettings, CFStringRef _Nullable * _Nonnull name) { Stop(__func__); }
OSStatus PMPrintSettingsGetValue(PMPrintSettings _Nonnull printSettings, CFStringRef _Nonnull key, CFTypeRef _Nullable * _Nonnull value) { Stop(__func__); }
OSStatus PMPrintSettingsSetJobName(PMPrintSettings _Nonnull printSettings, CFStringRef _Nonnull name) { Stop(__func__); }
OSStatus PMPrintSettingsSetValue(PMPrintSettings _Nonnull printSettings, CFStringRef _Nonnull key, CFTypeRef _Nullable value, Boolean locked) { Stop(__func__); }
OSStatus PMPrintSettingsToOptions(PMPrintSettings _Nonnull settings, char * _Nullable * _Nonnull options) { Stop(__func__); }
OSStatus PMPrintSettingsToOptionsWithPrinterAndPageFormat(PMPrintSettings _Nonnull settings, PMPrinter _Nonnull printer, PMPageFormat _Nullable pageFormat, char * _Nullable * _Nonnull options) { Stop(__func__); }
OSStatus PMPrinterCopyDescriptionURL(PMPrinter _Nonnull printer, CFStringRef _Nonnull descriptionType, CFURLRef _Nullable * _Nonnull fileURL) { Stop(__func__); }
OSStatus PMPrinterCopyDeviceURI(PMPrinter _Nonnull printer, CFURLRef _Nullable * _Nonnull deviceURI) { Stop(__func__); }
OSStatus PMPrinterCopyHostName(PMPrinter _Nonnull printer, CFStringRef _Nullable * _Nonnull hostNameP) { Stop(__func__); }
OSStatus PMPrinterCopyPresets(PMPrinter _Nonnull printer, CFArrayRef _Nullable * _Nonnull presetList) { Stop(__func__); }
OSStatus PMPrinterCopyState(PMPrinter _Nonnull printer, CFDictionaryRef _Nullable * _Nonnull stateDict) { Stop(__func__); }
PMPrinter _Nullable PMPrinterCreateFromPrinterID(CFStringRef _Nonnull printerID) { Stop(__func__); }
OSStatus PMPrinterGetCommInfo(PMPrinter _Nonnull printer, Boolean * _Nullable supportsControlCharRangeP, Boolean * _Nullable supportsEightBitP) { Stop(__func__); }
OSStatus PMPrinterGetDriverCreator(PMPrinter _Nonnull printer, OSType * _Nonnull creator) { Stop(__func__); }
OSStatus PMPrinterGetDriverReleaseInfo(PMPrinter _Nonnull printer, VersRec * _Nonnull release) { Stop(__func__); }
CFStringRef _Nullable PMPrinterGetID(PMPrinter _Nonnull printer) { Stop(__func__); }
OSStatus PMPrinterGetIndexedPrinterResolution(PMPrinter _Nonnull printer, UInt32 index, PMResolution * _Nonnull resolutionP) { Stop(__func__); }
OSStatus PMPrinterGetLanguageInfo(PMPrinter _Nonnull printer, PMLanguageInfo * _Nonnull info) { Stop(__func__); }
CFStringRef _Nullable PMPrinterGetLocation(PMPrinter _Nonnull printer) { Stop(__func__); }
OSStatus PMPrinterGetMakeAndModelName(PMPrinter _Nonnull printer, CFStringRef _Nullable * _Nonnull makeAndModel) { Stop(__func__); }
OSStatus PMPrinterGetMimeTypes(PMPrinter _Nonnull printer, PMPrintSettings _Nullable settings, CFArrayRef _Nullable * _Nonnull mimeTypes) { Stop(__func__); }
CFStringRef _Nullable PMPrinterGetName(PMPrinter _Nonnull printer) { Stop(__func__); }
OSStatus PMPrinterGetOutputResolution(PMPrinter _Nonnull printer, PMPrintSettings _Nonnull printSettings, PMResolution * _Nonnull resolutionP) { Stop(__func__); }
OSStatus PMPrinterGetPaperList(PMPrinter _Nonnull printer, CFArrayRef _Nullable * _Nonnull paperList) { Stop(__func__); }
OSStatus PMPrinterGetPrinterResolutionCount(PMPrinter _Nonnull printer, UInt32 * _Nonnull countP) { Stop(__func__); }
OSStatus PMPrinterGetState(PMPrinter _Nonnull printer, PMPrinterState * _Nonnull state) { Stop(__func__); }
Boolean PMPrinterIsDefault(PMPrinter _Nonnull printer) { Stop(__func__); }
Boolean PMPrinterIsFavorite(PMPrinter _Nonnull printer) { Stop(__func__); }
Boolean PMPrinterIsPostScriptCapable(PMPrinter _Nonnull printer) { Stop(__func__); }
OSStatus PMPrinterIsPostScriptPrinter(PMPrinter _Nonnull printer, Boolean * _Nonnull isPSPrinter) { Stop(__func__); }
OSStatus PMPrinterIsRemote(PMPrinter _Nonnull printer, Boolean * _Nonnull isRemoteP) { Stop(__func__); }
OSStatus PMPrinterPrintWithFile(PMPrinter _Nonnull printer, PMPrintSettings _Nonnull settings, PMPageFormat _Nullable format, CFStringRef _Nullable mimeType, CFURLRef _Nonnull fileURL) { Stop(__func__); }
OSStatus PMPrinterPrintWithProvider(PMPrinter _Nonnull printer, PMPrintSettings _Nonnull settings, PMPageFormat _Nullable format, CFStringRef _Nonnull mimeType, CGDataProviderRef _Nonnull provider) { Stop(__func__); }
OSStatus PMPrinterSendCommand(PMPrinter _Nonnull printer, CFStringRef _Nonnull commandString, CFStringRef _Nullable jobTitle, CFDictionaryRef _Nullable options) { Stop(__func__); }
OSStatus PMPrinterSetDefault(PMPrinter _Nonnull printer) { Stop(__func__); }
OSStatus PMPrinterSetOutputResolution(PMPrinter _Nonnull printer, PMPrintSettings _Nonnull printSettings, const PMResolution * _Nonnull resolutionP) { Stop(__func__); }
OSStatus PMPrinterWritePostScriptToURL(PMPrinter _Nonnull printer, PMPrintSettings _Nonnull settings, PMPageFormat _Nullable format, CFStringRef _Nullable mimeType, CFURLRef _Nonnull sourceFileURL, CFURLRef _Nonnull destinationFileURL) { Stop(__func__); }
OSStatus PMRelease(PMObject _Nullable object) { Stop(__func__); }
OSStatus PMRetain(PMObject _Nullable object) { Stop(__func__); }
OSStatus PMServerCreatePrinterList(PMServer _Nullable server, CFArrayRef _Nullable * _Nonnull printerList) { Stop(__func__); }
OSStatus PMServerLaunchPrinterBrowser(PMServer _Nullable server, CFDictionaryRef _Nullable options) { Stop(__func__); }
OSStatus PMSessionBeginCGDocumentNoDialog(PMPrintSession _Nonnull printSession, PMPrintSettings _Nonnull printSettings, PMPageFormat _Nonnull pageFormat) { Stop(__func__); }
OSStatus PMSessionBeginPageNoDialog(PMPrintSession _Nonnull printSession, PMPageFormat _Nullable pageFormat, const PMRect * _Nullable pageFrame) { Stop(__func__); }
OSStatus PMSessionCopyDestinationFormat(PMPrintSession _Nonnull printSession, PMPrintSettings _Nonnull printSettings, CFStringRef _Nullable * _Nonnull destFormatP) { Stop(__func__); }
OSStatus PMSessionCopyDestinationLocation(PMPrintSession _Nonnull printSession, PMPrintSettings _Nonnull printSettings, CFURLRef _Nullable * _Nonnull destLocationP) { Stop(__func__); }
OSStatus PMSessionCopyOutputFormatList(PMPrintSession _Nonnull printSession, PMDestinationType destType, CFArrayRef _Nullable * _Nonnull documentFormatP) { Stop(__func__); }
OSStatus PMSessionCreatePageFormatList(PMPrintSession _Nonnull printSession, PMPrinter _Nullable printer, CFArrayRef _Nullable * _Nonnull pageFormatList) { Stop(__func__); }
OSStatus PMSessionCreatePrinterList(PMPrintSession _Nonnull printSession, CFArrayRef _Nullable * _Nonnull printerList, CFIndex * _Nullable currentIndex, PMPrinter _Nullable * _Nullable currentPrinter) { Stop(__func__); }
OSStatus PMSessionDefaultPageFormat(PMPrintSession _Nonnull printSession, PMPageFormat _Nonnull pageFormat) { Stop(__func__); }
OSStatus PMSessionDefaultPrintSettings(PMPrintSession _Nonnull printSession, PMPrintSettings _Nonnull printSettings) { Stop(__func__); }
OSStatus PMSessionEndDocumentNoDialog(PMPrintSession _Nonnull printSession) { Stop(__func__); }
OSStatus PMSessionEndPageNoDialog(PMPrintSession _Nonnull printSession) { Stop(__func__); }
OSStatus PMSessionError(PMPrintSession _Nonnull printSession) { Stop(__func__); }
OSStatus PMSessionGetCGGraphicsContext(PMPrintSession _Nonnull printSession, CGContextRef _Nullable * _Nonnull context) { Stop(__func__); }
OSStatus PMSessionGetCurrentPrinter(PMPrintSession _Nonnull printSession, PMPrinter _Nullable * _Nonnull currentPrinter) { Stop(__func__); }
OSStatus PMSessionGetDataFromSession(PMPrintSession _Nonnull printSession, CFStringRef _Nonnull key, CFTypeRef _Nullable * _Nonnull data) { Stop(__func__); }
OSStatus PMSessionGetDestinationType(PMPrintSession _Nonnull printSession, PMPrintSettings _Nonnull printSettings, PMDestinationType * _Nonnull destTypeP) { Stop(__func__); }
OSStatus PMSessionSetCurrentPMPrinter(PMPrintSession _Nonnull session, PMPrinter _Nonnull printer) { Stop(__func__); }
OSStatus PMSessionSetDataInSession(PMPrintSession _Nonnull printSession, CFStringRef _Nonnull key, CFTypeRef _Nonnull data) { Stop(__func__); }
OSStatus PMSessionSetDestination(PMPrintSession _Nonnull printSession, PMPrintSettings _Nonnull printSettings, PMDestinationType destType, CFStringRef _Nullable destFormat, CFURLRef _Nullable destLocation) { Stop(__func__); }
OSStatus PMSessionSetError(PMPrintSession _Nonnull printSession, OSStatus printError) { Stop(__func__); }
OSStatus PMSessionValidatePageFormat(PMPrintSession _Nonnull printSession, PMPageFormat _Nonnull pageFormat, Boolean * _Nullable changed) { Stop(__func__); }
OSStatus PMSessionValidatePrintSettings(PMPrintSession _Nonnull printSession, PMPrintSettings _Nonnull printSettings, Boolean * _Nullable changed) { Stop(__func__); }
OSStatus PMSetCollate(PMPrintSettings _Nonnull printSettings, Boolean collate) { Stop(__func__); }
OSStatus PMSetCopies(PMPrintSettings _Nonnull printSettings, UInt32 copies, Boolean lock) { Stop(__func__); }
OSStatus PMSetDuplex(PMPrintSettings _Nonnull printSettings, PMDuplexMode duplexSetting) { Stop(__func__); }
OSStatus PMSetFirstPage(PMPrintSettings _Nonnull printSettings, UInt32 first, Boolean lock) { Stop(__func__); }
OSStatus PMSetLastPage(PMPrintSettings _Nonnull printSettings, UInt32 last, Boolean lock) { Stop(__func__); }
OSStatus PMSetOrientation(PMPageFormat _Nonnull pageFormat, PMOrientation orientation, Boolean lock) { Stop(__func__); }
OSStatus PMSetPageFormatExtendedData(PMPageFormat _Nonnull pageFormat, OSType dataID, UInt32 size, void * _Nonnull extendedData) { Stop(__func__); }
OSStatus PMSetPageRange(PMPrintSettings _Nonnull printSettings, UInt32 minPage, UInt32 maxPage) { Stop(__func__); }
OSStatus PMSetScale(PMPageFormat _Nonnull pageFormat, double scale) { Stop(__func__); }
OSStatus PMWorkflowCopyItems(CFArrayRef _Nullable * _Nonnull workflowItems) { Stop(__func__); }
OSStatus PMWorkflowSubmitPDFWithOptions(CFURLRef _Nonnull workflowItem, CFStringRef _Nullable title, const char * _Nullable options, CFURLRef _Nonnull pdfFile) { Stop(__func__); }
OSStatus PMWorkflowSubmitPDFWithSettings(CFURLRef _Nonnull workflowItem, PMPrintSettings _Nonnull settings, CFURLRef _Nonnull pdfFile) { Stop(__func__); }
