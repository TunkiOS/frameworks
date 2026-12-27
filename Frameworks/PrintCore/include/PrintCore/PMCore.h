#pragma once
#include <os/availability.h>
#include <CoreGraphics/CoreGraphics.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

CF_IMPLICIT_BRIDGING_ENABLED

extern OSStatus PMRetain(PMObject _Nullable object);
extern OSStatus PMRelease(PMObject _Nullable object);
extern OSStatus PMCreateSession(PMPrintSession _Nullable * _Nonnull printSession);
extern OSStatus PMSessionError(PMPrintSession _Nonnull printSession);
extern OSStatus PMSessionSetError(PMPrintSession _Nonnull printSession, OSStatus printError);
extern OSStatus PMSessionBeginCGDocumentNoDialog(PMPrintSession _Nonnull printSession, PMPrintSettings _Nonnull printSettings, PMPageFormat _Nonnull pageFormat) API_AVAILABLE(macos(10.4));
extern OSStatus PMSessionEndDocumentNoDialog(PMPrintSession _Nonnull printSession);
extern OSStatus PMSessionBeginPageNoDialog(PMPrintSession _Nonnull printSession, PMPageFormat _Nullable pageFormat, const PMRect * _Nullable pageFrame);
extern OSStatus PMSessionEndPageNoDialog(PMPrintSession _Nonnull printSession);
extern OSStatus PMSessionGetCGGraphicsContext(PMPrintSession _Nonnull printSession, CGContextRef _Nullable * _Nonnull context) API_AVAILABLE(macos(10.4));
extern OSStatus PMSessionGetDestinationType(PMPrintSession _Nonnull printSession, PMPrintSettings _Nonnull printSettings, PMDestinationType * _Nonnull destTypeP) API_AVAILABLE(macos(10.1));
extern OSStatus PMSessionCopyDestinationFormat(PMPrintSession _Nonnull printSession, PMPrintSettings _Nonnull printSettings, CFStringRef _Nullable * _Nonnull destFormatP) API_AVAILABLE(macos(10.1));
extern OSStatus PMSessionCopyDestinationLocation(PMPrintSession _Nonnull printSession, PMPrintSettings _Nonnull printSettings, CFURLRef _Nullable * _Nonnull destLocationP) API_AVAILABLE(macos(10.1));
extern OSStatus PMSessionSetDestination(PMPrintSession _Nonnull printSession, PMPrintSettings _Nonnull printSettings, PMDestinationType destType, CFStringRef _Nullable destFormat, CFURLRef _Nullable destLocation) API_AVAILABLE(macos(10.1));
extern OSStatus PMSessionCopyOutputFormatList(PMPrintSession _Nonnull printSession, PMDestinationType destType, CFArrayRef _Nullable * _Nonnull documentFormatP) API_AVAILABLE(macos(10.1));
extern OSStatus PMSessionCreatePageFormatList(PMPrintSession _Nonnull printSession, PMPrinter _Nullable printer, CFArrayRef _Nullable * _Nonnull pageFormatList) API_AVAILABLE(macos(10.1));
extern OSStatus PMSessionCreatePrinterList(PMPrintSession _Nonnull printSession, CFArrayRef _Nullable * _Nonnull printerList, CFIndex * _Nullable currentIndex, PMPrinter _Nullable * _Nullable currentPrinter) API_AVAILABLE(macos(10.1));
extern OSStatus PMSessionGetCurrentPrinter(PMPrintSession _Nonnull printSession, PMPrinter _Nullable * _Nonnull currentPrinter);
extern OSStatus PMSessionSetCurrentPMPrinter(PMPrintSession _Nonnull session, PMPrinter _Nonnull printer) API_AVAILABLE(macos(10.3));
extern OSStatus PMSessionGetDataFromSession(PMPrintSession _Nonnull printSession, CFStringRef _Nonnull key, CFTypeRef _Nullable * _Nonnull data);
extern OSStatus PMSessionSetDataInSession(PMPrintSession _Nonnull printSession, CFStringRef _Nonnull key, CFTypeRef _Nonnull data);
extern OSStatus PMCreatePageFormat(PMPageFormat _Nullable * _Nonnull pageFormat);
extern OSStatus PMSessionDefaultPageFormat(PMPrintSession _Nonnull printSession, PMPageFormat _Nonnull pageFormat);
extern OSStatus PMSessionValidatePageFormat(PMPrintSession _Nonnull printSession, PMPageFormat _Nonnull pageFormat, Boolean * _Nullable changed);
extern OSStatus PMCopyPageFormat(PMPageFormat _Nonnull formatSrc, PMPageFormat _Nonnull formatDest);
extern OSStatus PMCreatePageFormatWithPMPaper(PMPageFormat _Nullable * _Nonnull pageFormat, PMPaper _Nonnull paper) API_AVAILABLE(macos(10.3));
extern OSStatus PMPageFormatCreateDataRepresentation(PMPageFormat _Nonnull pageFormat, CFDataRef _Nullable * _Nonnull data, PMDataFormat format) API_AVAILABLE(macos(10.5));
extern OSStatus PMPageFormatCreateWithDataRepresentation(CFDataRef _Nonnull data, PMPageFormat _Nullable * _Nonnull pageFormat) API_AVAILABLE(macos(10.5));
extern OSStatus PMGetAdjustedPageRect(PMPageFormat _Nonnull pageFormat, PMRect * _Nonnull pageRect);
extern OSStatus PMGetAdjustedPaperRect(PMPageFormat _Nonnull pageFormat, PMRect * _Nonnull paperRect);
extern OSStatus PMGetOrientation(PMPageFormat _Nonnull pageFormat, PMOrientation * _Nonnull orientation);
extern OSStatus PMGetPageFormatExtendedData(PMPageFormat _Nonnull pageFormat, OSType dataID, UInt32 * _Nullable size, void * _Nullable extendedData);
extern OSStatus PMPageFormatGetPrinterID(PMPageFormat _Nonnull pageFormat, CFStringRef _Nullable * _Nonnull printerID) API_AVAILABLE(macos(10.5));
extern OSStatus PMGetScale(PMPageFormat _Nonnull pageFormat, double * _Nonnull scale);
extern OSStatus PMGetUnadjustedPageRect(PMPageFormat _Nonnull pageFormat, PMRect * _Nonnull pageRect);
extern OSStatus PMGetUnadjustedPaperRect(PMPageFormat _Nonnull pageFormat, PMRect * _Nonnull paperRect);
extern OSStatus PMSetOrientation(PMPageFormat _Nonnull pageFormat, PMOrientation orientation, Boolean lock);
extern OSStatus PMSetPageFormatExtendedData(PMPageFormat _Nonnull pageFormat, OSType dataID, UInt32 size, void * _Nonnull extendedData);
extern OSStatus PMSetScale(PMPageFormat _Nonnull pageFormat, double scale);
extern OSStatus PMCreatePrintSettings(PMPrintSettings _Nullable * _Nonnull printSettings);
extern OSStatus PMSessionDefaultPrintSettings(PMPrintSession _Nonnull printSession, PMPrintSettings _Nonnull printSettings);
extern OSStatus PMSessionValidatePrintSettings(PMPrintSession _Nonnull printSession, PMPrintSettings _Nonnull printSettings, Boolean * _Nullable changed);
extern OSStatus PMCopyPrintSettings(PMPrintSettings _Nonnull settingSrc, PMPrintSettings _Nonnull settingDest);
extern OSStatus PMPrintSettingsCreateDataRepresentation(PMPrintSettings _Nonnull printSettings, CFDataRef _Nullable * _Nonnull data, PMDataFormat format) API_AVAILABLE(macos(10.5));
extern OSStatus PMPrintSettingsCreateWithDataRepresentation(CFDataRef _Nonnull data, PMPrintSettings _Nullable * _Nonnull printSettings) API_AVAILABLE(macos(10.5));
extern OSStatus PMGetCollate(PMPrintSettings _Nonnull printSettings, Boolean * _Nonnull collate) API_AVAILABLE(macos(10.2));
extern OSStatus PMGetCopies(PMPrintSettings _Nonnull printSettings, UInt32 * _Nonnull copies);
extern OSStatus PMGetDuplex(PMPrintSettings _Nonnull printSettings, PMDuplexMode * _Nonnull duplexSetting) API_AVAILABLE(macos(10.4));
extern OSStatus PMGetFirstPage(PMPrintSettings _Nonnull printSettings, UInt32 * _Nonnull first);
extern OSStatus PMGetLastPage(PMPrintSettings _Nonnull printSettings, UInt32 * _Nonnull last);
extern OSStatus PMGetPageRange(PMPrintSettings _Nonnull printSettings, UInt32 * _Nonnull minPage, UInt32 * _Nonnull maxPage);
extern OSStatus PMPrintSettingsGetJobName(PMPrintSettings _Nonnull printSettings, CFStringRef _Nullable * _Nonnull name) API_AVAILABLE(macos(10.4));
extern OSStatus PMPrintSettingsGetValue(PMPrintSettings _Nonnull printSettings, CFStringRef _Nonnull key, CFTypeRef _Nullable * _Nonnull value) API_AVAILABLE(macos(10.4));
extern OSStatus PMSetCollate(PMPrintSettings _Nonnull printSettings, Boolean collate) API_AVAILABLE(macos(10.2));
extern OSStatus PMSetCopies(PMPrintSettings _Nonnull printSettings, UInt32 copies, Boolean lock);
extern OSStatus PMSetDuplex(PMPrintSettings _Nonnull printSettings, PMDuplexMode duplexSetting) API_AVAILABLE(macos(10.4));
extern OSStatus PMSetFirstPage(PMPrintSettings _Nonnull printSettings, UInt32 first, Boolean lock);
extern OSStatus PMSetLastPage(PMPrintSettings _Nonnull printSettings, UInt32 last, Boolean lock);
extern OSStatus PMSetPageRange(PMPrintSettings _Nonnull printSettings, UInt32 minPage, UInt32 maxPage);
extern OSStatus PMPrintSettingsSetJobName(PMPrintSettings _Nonnull printSettings, CFStringRef _Nonnull name) API_AVAILABLE(macos(10.4));
extern OSStatus PMPrintSettingsSetValue(PMPrintSettings _Nonnull printSettings, CFStringRef _Nonnull key, CFTypeRef _Nullable value, Boolean locked) API_AVAILABLE(macos(10.4));
extern OSStatus PMPrintSettingsCopyAsDictionary(PMPrintSettings _Nonnull printSettings, CFDictionaryRef _Nullable * _Nonnull settingsDictionary) API_AVAILABLE(macos(10.5));
extern OSStatus PMPrintSettingsCopyKeys(PMPrintSettings _Nonnull printSettings, CFArrayRef _Nullable * _Nonnull settingsKeys) API_AVAILABLE(macos(10.5));
extern OSStatus PMCreateGenericPrinter(PMPrinter _Nullable * _Nonnull printer) API_AVAILABLE(macos(10.5));
extern OSStatus PMServerCreatePrinterList(PMServer _Nullable server, CFArrayRef _Nullable * _Nonnull printerList) API_AVAILABLE(macos(10.2));
extern OSStatus PMServerLaunchPrinterBrowser(PMServer _Nullable server, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.5));
extern PMPrinter _Nullable PMPrinterCreateFromPrinterID(CFStringRef _Nonnull printerID) API_AVAILABLE(macos(10.4));
extern OSStatus PMPrinterCopyDescriptionURL(PMPrinter _Nonnull printer, CFStringRef _Nonnull descriptionType, CFURLRef _Nullable * _Nonnull fileURL) API_AVAILABLE(macos(10.4));
extern OSStatus PMPrinterCopyDeviceURI(PMPrinter _Nonnull printer, CFURLRef _Nullable * _Nonnull deviceURI) API_AVAILABLE(macos(10.4));
extern OSStatus PMPrinterCopyHostName(PMPrinter _Nonnull printer, CFStringRef _Nullable * _Nonnull hostNameP) API_AVAILABLE(macos(10.3));
extern OSStatus PMPrinterCopyPresets(PMPrinter _Nonnull printer, CFArrayRef _Nullable * _Nonnull presetList) API_AVAILABLE(macos(10.3));
extern OSStatus PMPrinterGetCommInfo(PMPrinter _Nonnull printer, Boolean * _Nullable supportsControlCharRangeP, Boolean * _Nullable supportsEightBitP) API_AVAILABLE(macos(10.3));
extern CFStringRef _Nullable PMPrinterGetID(PMPrinter _Nonnull printer) API_AVAILABLE(macos(10.2));
extern CFStringRef _Nullable PMPrinterGetLocation(PMPrinter _Nonnull printer) API_AVAILABLE(macos(10.2));
extern OSStatus PMPrinterGetDriverCreator(PMPrinter _Nonnull printer, OSType * _Nonnull creator);
extern OSStatus PMPrinterGetDriverReleaseInfo(PMPrinter _Nonnull printer, VersRec * _Nonnull release) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus PMPrinterGetPrinterResolutionCount(PMPrinter _Nonnull printer, UInt32 * _Nonnull countP);
extern OSStatus PMPrinterGetIndexedPrinterResolution(PMPrinter _Nonnull printer, UInt32 index, PMResolution * _Nonnull resolutionP);
OSStatus PMPrinterGetOutputResolution(PMPrinter _Nonnull printer, PMPrintSettings _Nonnull printSettings, PMResolution * _Nonnull resolutionP) API_AVAILABLE(macos(10.5));
OSStatus PMPrinterSetOutputResolution(PMPrinter _Nonnull printer, PMPrintSettings _Nonnull printSettings, const PMResolution * _Nonnull resolutionP) API_AVAILABLE(macos(10.5));
extern OSStatus PMPrinterGetLanguageInfo(PMPrinter _Nonnull printer, PMLanguageInfo * _Nonnull info) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus PMPrinterGetMakeAndModelName(PMPrinter _Nonnull printer, CFStringRef _Nullable * _Nonnull makeAndModel) API_AVAILABLE(macos(10.2));
extern OSStatus PMPrinterGetMimeTypes(PMPrinter _Nonnull printer, PMPrintSettings _Nullable settings, CFArrayRef _Nullable * _Nonnull mimeTypes) API_AVAILABLE(macos(10.3));
extern CFStringRef _Nullable PMPrinterGetName(PMPrinter _Nonnull printer) API_AVAILABLE(macos(10.2));
extern OSStatus PMPrinterGetPaperList(PMPrinter _Nonnull printer, CFArrayRef _Nullable * _Nonnull paperList) API_AVAILABLE(macos(10.3));
extern OSStatus PMPrinterGetState(PMPrinter _Nonnull printer, PMPrinterState * _Nonnull state) API_AVAILABLE(macos(10.2));
extern Boolean PMPrinterIsDefault(PMPrinter _Nonnull printer) API_AVAILABLE(macos(10.2));
extern Boolean PMPrinterIsFavorite(PMPrinter _Nonnull printer) API_AVAILABLE(macos(10.2));
extern Boolean PMPrinterIsPostScriptCapable(PMPrinter _Nonnull printer) API_AVAILABLE(macos(10.2));
extern OSStatus PMPrinterIsPostScriptPrinter(PMPrinter _Nonnull printer, Boolean * _Nonnull isPSPrinter) API_AVAILABLE(macos(10.5));
extern OSStatus PMPrinterIsRemote(PMPrinter _Nonnull printer, Boolean * _Nonnull isRemoteP) API_AVAILABLE(macos(10.3));
extern OSStatus PMPrinterSetDefault(PMPrinter _Nonnull printer) API_AVAILABLE(macos(10.5));
extern OSStatus PMPresetCopyName(PMPreset _Nonnull preset, CFStringRef _Nullable * _Nonnull name) API_AVAILABLE(macos(10.3));
extern OSStatus PMPresetCreatePrintSettings(PMPreset _Nonnull preset, PMPrintSession _Nonnull session, PMPrintSettings _Nullable * _Nonnull printSettings) API_AVAILABLE(macos(10.3));
extern OSStatus PMPresetGetAttributes(PMPreset _Nonnull preset, CFDictionaryRef _Nullable * _Nonnull attributes) API_AVAILABLE(macos(10.3));
extern OSStatus PMGetPageFormatPaper(PMPageFormat _Nonnull format, PMPaper _Nullable * _Nonnull paper) API_AVAILABLE(macos(10.3));
extern OSStatus PMPaperCreateCustom(PMPrinter _Nullable printer, CFStringRef _Nullable id, CFStringRef _Nullable name, double width, double height, const PMPaperMargins * _Nonnull margins, PMPaper _Nullable * _Nonnull paperP) API_AVAILABLE(macos(10.5));
extern OSStatus PMPaperGetWidth(PMPaper _Nonnull paper, double * _Nonnull paperWidth) API_AVAILABLE(macos(10.3));
extern OSStatus PMPaperGetHeight(PMPaper _Nonnull paper, double * _Nonnull paperHeight) API_AVAILABLE(macos(10.3));
extern OSStatus PMPaperGetMargins(PMPaper _Nonnull paper, PMPaperMargins * _Nonnull paperMargins) API_AVAILABLE(macos(10.3));
extern OSStatus PMPaperGetID(PMPaper _Nonnull paper, CFStringRef _Nullable * _Nonnull paperID) API_AVAILABLE(macos(10.3));
extern OSStatus PMPaperGetPPDPaperName(PMPaper _Nonnull paper, CFStringRef _Nullable * _Nonnull paperName) API_AVAILABLE(macos(10.5));
extern OSStatus PMPaperCreateLocalizedName(PMPaper _Nonnull paper, PMPrinter _Nonnull printer, CFStringRef _Nullable * _Nonnull paperName) API_AVAILABLE(macos(10.5));
extern OSStatus PMPaperGetPrinterID(PMPaper _Nonnull paper, CFStringRef _Nullable * _Nonnull printerID) API_AVAILABLE(macos(10.5));
extern Boolean PMPaperIsCustom(PMPaper _Nonnull paper) API_AVAILABLE(macos(10.5));
extern OSStatus PMWorkflowCopyItems(CFArrayRef _Nullable * _Nonnull workflowItems) API_AVAILABLE(macos(10.3));
extern OSStatus PMWorkflowSubmitPDFWithOptions(CFURLRef _Nonnull workflowItem, CFStringRef _Nullable title, const char * _Nullable options, CFURLRef _Nonnull pdfFile) API_AVAILABLE(macos(10.3));
extern OSStatus PMWorkflowSubmitPDFWithSettings(CFURLRef _Nonnull workflowItem, PMPrintSettings _Nonnull settings, CFURLRef _Nonnull pdfFile) API_AVAILABLE(macos(10.3));
extern OSStatus PMPrinterPrintWithProvider(PMPrinter _Nonnull printer, PMPrintSettings _Nonnull settings, PMPageFormat _Nullable format, CFStringRef _Nonnull mimeType, CGDataProviderRef _Nonnull provider) API_AVAILABLE(macos(10.3));
extern OSStatus PMPrinterPrintWithFile(PMPrinter _Nonnull printer, PMPrintSettings _Nonnull settings, PMPageFormat _Nullable format, CFStringRef _Nullable mimeType, CFURLRef _Nonnull fileURL) API_AVAILABLE(macos(10.3));
extern OSStatus PMPrinterWritePostScriptToURL(PMPrinter _Nonnull printer, PMPrintSettings _Nonnull settings, PMPageFormat _Nullable format, CFStringRef _Nullable mimeType, CFURLRef _Nonnull sourceFileURL, CFURLRef _Nonnull destinationFileURL) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSStatus PMPrintSettingsToOptions(PMPrintSettings _Nonnull settings, char * _Nullable * _Nonnull options) API_AVAILABLE(macos(10.3));
extern OSStatus PMPrintSettingsToOptionsWithPrinterAndPageFormat(PMPrintSettings _Nonnull settings, PMPrinter _Nonnull printer, PMPageFormat _Nullable pageFormat, char * _Nullable * _Nonnull options) API_AVAILABLE(macos(10.5));
extern OSStatus PMPrinterSendCommand(PMPrinter _Nonnull printer, CFStringRef _Nonnull commandString, CFStringRef _Nullable jobTitle, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.6));
extern OSStatus PMPrinterCopyState(PMPrinter _Nonnull printer, CFDictionaryRef _Nullable * _Nonnull stateDict) API_AVAILABLE(macos(10.6));
extern OSStatus PMCopyAvailablePPDs(PMPPDDomain domain, CFArrayRef _Nullable * _Nonnull ppds) API_AVAILABLE(macos(10.3));
extern OSStatus PMCopyLocalizedPPD(CFURLRef _Nonnull ppd, CFURLRef _Nullable * _Nonnull localizedPPD) API_AVAILABLE(macos(10.3));
extern OSStatus PMCopyPPDData(CFURLRef _Nonnull ppd, CFDataRef _Nullable * _Nonnull data) API_AVAILABLE(macos(10.3));
extern CGImageRef _Nullable PMCGImageCreateWithEPSDataProvider(CGDataProviderRef _Nullable epsDataProvider, CGImageRef _Nonnull epsPreview) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));

CF_IMPLICIT_BRIDGING_DISABLED

#ifdef __cplusplus
}
#endif
