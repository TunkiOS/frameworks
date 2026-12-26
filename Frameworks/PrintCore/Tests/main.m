// Tests of PrintCore through its public interface. They hold for the system's framework too: compiled with SYSTEM
// defined, the program tests that, and leaves out what depends on there being no printers or would need one.
// Nothing is sent to a printer: the only document goes to a temporary PDF file. What was observed is of macOS 27.0.
#import <Foundation/Foundation.h>
#ifdef SYSTEM
#import <ApplicationServices/ApplicationServices.h>
#else
#import <PrintCore/PrintCore.h>
#endif

// The documents the tests make are read back with Core Graphics.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");

static int checks, failures;
#define CHECK(condition) \
    do { \
        checks++; \
        if (!(condition)) failures++, fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
    } while (0)

static PMPrintSession session;
static PMPrinter generic;

static PMPageFormat DefaultFormat(void) {
    PMPageFormat format = NULL;
    CHECK(PMCreatePageFormat(&format) == 0);
    CHECK(PMSessionDefaultPageFormat(session, format) == 0);
    return format;
}

static PMPrintSettings DefaultSettings(void) {
    PMPrintSettings settings = NULL;
    CHECK(PMCreatePrintSettings(&settings) == 0);
    CHECK(PMSessionDefaultPrintSettings(session, settings) == 0);
    return settings;
}

typedef OSStatus (*RectGetter)(PMPageFormat, PMRect *);
static BOOL RectIs(RectGetter get, PMPageFormat format, double top, double left, double bottom, double right) {
    PMRect rect = {-1, -1, -1, -1};
    return get(format, &rect) == 0 && fabs(rect.top - top) < 1e-6 && fabs(rect.left - left) < 1e-6 &&
        fabs(rect.bottom - bottom) < 1e-6 && fabs(rect.right - right) < 1e-6;
}

static void TestEmptyObjects(void) {
    PMPageFormat format = NULL;
    CHECK(PMCreatePageFormat(&format) == 0);
    double scale = 0;
    PMOrientation orientation = 0;
    PMRect rect = {1, 1, 1, 1};
    CHECK(PMGetScale(format, &scale) == kPMKeyNotFound && scale == 100);
    CHECK(PMGetOrientation(format, &orientation) == kPMKeyNotFound && orientation == kPMPortrait);
    CHECK(PMGetAdjustedPageRect(format, &rect) == kPMSubTicketNotFound && rect.bottom == 0);
    CHECK(PMSessionValidatePageFormat(session, format, NULL) == kPMSubTicketNotFound);
    PMPaper paper = NULL;
    double width = 9;
    CFStringRef name = NULL;
    CHECK(PMGetPageFormatPaper(format, &paper) == 0 && paper);
    CHECK(PMPaperGetWidth(paper, &width) == 0 && width == 0);
    CHECK(PMPaperGetID(paper, &name) == 0 && [(__bridge id)name isEqual:@"Unknown"]);
    PMRelease(format);

    PMPrintSettings settings = NULL;
    CHECK(PMCreatePrintSettings(&settings) == 0);
    UInt32 number = 9;
    CHECK(PMGetCopies(settings, &number) == kPMKeyNotFound && number == 0);
    CHECK(PMGetDuplex(settings, &number) == kPMKeyNotFound && number == kPMDuplexNone);
    CFDictionaryRef all = NULL;
    CHECK(PMPrintSettingsCopyAsDictionary(settings, &all) == 0);
    CHECK([CFBridgingRelease(all) isEqual:@{@"com.apple.print.ticket.type" : @"com.apple.print.PrintSettingsTicket"}]);
    PMRelease(settings);
    CHECK(PMRetain(NULL) == 0 && PMRelease(NULL) == 0);
}

static void TestMissingArguments(void) {
    PMPageFormat format = DefaultFormat();
    PMPrintSettings settings = DefaultSettings();
    double number = 0;
    UInt32 count = 0;
    CFTypeRef value = NULL;
    PMPaper paper = NULL;
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wnonnull"
    CHECK(PMCreateSession(NULL) == kPMInvalidParameter);
    CHECK(PMGetScale(NULL, &number) == kPMInvalidPageFormat);
    CHECK(PMGetScale(format, NULL) == kPMInvalidParameter);
    CHECK(PMCopyPageFormat(format, NULL) == kPMInvalidPageFormat);
    CHECK(PMGetPageFormatPaper(NULL, &paper) == kPMInvalidParameter);
    CHECK(PMGetCopies(NULL, &count) == kPMInvalidPrintSettings);
    CHECK(PMGetCopies(settings, NULL) == kPMInvalidParameter);
    CHECK(PMGetPageRange(settings, NULL, &count) == 0);
    CHECK(PMPrintSettingsGetValue(settings, NULL, &value) == kPMInvalidParameter);
    CHECK(PMPrintSettingsSetJobName(settings, NULL) == kPMInvalidParameter);
    CHECK(PMPrintSettingsCreateDataRepresentation(settings, NULL, kPMDataFormatXMLDefault) == kPMInvalidParameter);
    CHECK(PMPrintSettingsCreateWithDataRepresentation(NULL, &settings) == kPMInvalidParameter);
    CHECK(PMCreatePageFormatWithPMPaper(&format, NULL) == kPMInvalidParameter);
    CHECK(PMSessionError(NULL) == kPMInvalidPrintSession);
    CHECK(PMSessionDefaultPageFormat(NULL, format) == kPMInvalidPrintSession);
    CHECK(PMSessionDefaultPageFormat(session, NULL) == kPMInvalidPageFormat);
    CHECK(PMSessionDefaultPrintSettings(session, NULL) == kPMInvalidPrintSettings);
    CHECK(PMPaperGetWidth(NULL, &number) == kPMInvalidParameter);
    CHECK(!PMPaperIsCustom(NULL) && !PMPrinterIsFavorite(NULL) && !PMPrinterGetName(NULL));
    CHECK(PMPrinterGetState(NULL, &(PMPrinterState){0}) == kPMInvalidPrinter);
#pragma clang diagnostic pop
    PMRelease(format);
    PMRelease(settings);
}

static void TestPageFormat(void) {
    PMPaperMargins margins = {10, 20, 30, 40};
    PMPaper paper = NULL;
    CHECK(PMPaperCreateCustom(generic, CFSTR("my-id"), CFSTR("My Name"), 300, 500, &margins, &paper) == 0);
    PMPageFormat format = NULL;
    CHECK(PMCreatePageFormatWithPMPaper(&format, paper) == 0);
    PMPaper first = NULL, second = NULL;
    CHECK(PMGetPageFormatPaper(format, &first) == 0 && PMGetPageFormatPaper(format, &second) == 0 && first == second);
    double number = 0;
    CHECK(PMPaperIsCustom(first) && PMPaperGetHeight(first, &number) == 0 && number == 500);
    PMPaperMargins read = {0};
    CHECK(PMPaperGetMargins(first, &read) == 0 && !memcmp(&read, &margins, sizeof read));
    CHECK(RectIs(PMGetUnadjustedPageRect, format, 0, 0, 460, 240));
    CHECK(RectIs(PMGetUnadjustedPaperRect, format, -10, -20, 490, 280));

    // The rectangles follow once the format is validated.
    Boolean changed = 9;
    CHECK(PMSetOrientation(format, kPMLandscape, false) == 0 && PMSetScale(format, 50) == 0);
    CHECK(RectIs(PMGetAdjustedPageRect, format, 0, 0, 460, 240));
    CHECK(PMSessionValidatePageFormat(session, format, &changed) == 0 && !changed);
    CHECK(RectIs(PMGetAdjustedPageRect, format, 0, 0, 480, 920));
    CHECK(RectIs(PMGetAdjustedPaperRect, format, -80, -20, 520, 980));
    CHECK(RectIs(PMGetUnadjustedPageRect, format, 0, 0, 460, 240));
    CHECK(PMSetScale(format, 100) == 0 && PMSetOrientation(format, kPMReversePortrait, false) == 0);
    CHECK(PMSessionValidatePageFormat(session, format, NULL) == 0);
    CHECK(RectIs(PMGetAdjustedPaperRect, format, -30, -40, 470, 260));
    CHECK(PMSetOrientation(format, kPMReverseLandscape, false) == 0);
    CHECK(PMSessionValidatePageFormat(session, format, NULL) == 0);
    CHECK(RectIs(PMGetAdjustedPaperRect, format, -20, -30, 280, 470));
    CHECK(PMSetOrientation(format, 0, false) == kPMInvalidParameter && PMSetOrientation(format, 5, false) == kPMInvalidParameter);

    // A useless scale is kept until validation, which resets the format.
    CHECK(PMSetScale(format, 0) == 0 && PMGetScale(format, &number) == 0 && number == 0);
    CHECK(PMSessionValidatePageFormat(session, format, &changed) == 0 && changed);
    PMOrientation orientation = 0;
    CHECK(PMGetScale(format, &number) == 0 && number == 100);
    CHECK(PMGetOrientation(format, &orientation) == 0 && orientation == kPMPortrait);

    PMPageFormat copy = NULL;
    CHECK(PMCreatePageFormat(&copy) == 0 && PMSetScale(format, 75) == 0 && PMCopyPageFormat(format, copy) == 0);
    CHECK(PMGetScale(copy, &number) == 0 && number == 75);
    PMRelease(copy);
    PMRelease(format);
    PMRelease(paper);
}

static void TestPapers(void) {
    PMPaperMargins margins = {0};
    PMPaper paper = NULL;
    CFStringRef text = NULL;
    CHECK(PMPaperCreateCustom(NULL, NULL, CFSTR("My Name"), 300, 500, &margins, &paper) == 0);
    CHECK(PMPaperGetID(paper, &text) == 0 && [(__bridge id)text isEqual:@"Unknown"]);
    CHECK(PMPaperGetPPDPaperName(paper, &text) == kPMNoSuchEntry && !text);
    CHECK(PMPaperCreateLocalizedName(paper, generic, &text) == 0 && [CFBridgingRelease(text) isEqual:@"My Name"]);
    PMRelease(paper);

    CFArrayRef papers = NULL, again = NULL;
    CHECK(PMPrinterGetPaperList(generic, &papers) == 0 && PMPrinterGetPaperList(generic, &again) == 0 && papers == again);
    CHECK(papers && CFArrayGetCount(papers) == 14);
    NSArray *expected = @[
        @[ @"na-letter", @"Letter", @612, @792, @40 ], @[ @"na-legal", @"Legal", @612, @1008, @40 ],
        @[ @"iso-a4", @"A4", @595, @842, @41 ], @[ @"iso-a5", @"A5", @420, @595, @18 ],
        @[ @"jis-b5", @"B5", @516, @729, @18 ], @[ @"iso-b5", @"ISOB5", @499, @709, @18 ],
        @[ @"na-number-10-envelope", @"Env10", @297, @684, @40 ], @[ @"iso-designated", @"EnvDL", @312, @624, @18 ],
        @[ @"tabloid", @"Tabloid", @792, @1224, @18 ], @[ @"iso-a3", @"A3", @842, @1191, @18 ],
        @[ @"arch-b", @"ARCHB", @864, @1296, @18 ], @[ @"ROC 16K", @"roc16K", @558, @774, @18 ],
        @[ @"Envelope Choukei 3", @"EnvChou3", @340, @666, @18 ], @[ @"super-b", @"13x19", @936, @1368, @18 ],
    ];
    for (NSUInteger i = 0; i < expected.count && papers; i++) {
        PMPaper each = (PMPaper)CFArrayGetValueAtIndex(papers, (CFIndex)i);
        double width = 0, height = 0;
        CFStringRef id_ = NULL, name = NULL;
        CHECK(PMPaperGetID(each, &id_) == 0 && PMPaperGetPPDPaperName(each, &name) == 0);
        CHECK(PMPaperGetWidth(each, &width) == 0 && PMPaperGetHeight(each, &height) == 0);
        CHECK(PMPaperGetMargins(each, &margins) == 0 && margins.top == 18 && margins.left == 18 && margins.right == 18);
        CHECK(([expected[i] isEqual:@[ (__bridge id)id_, (__bridge id)name, @(width), @(height), @(margins.bottom) ]]));
        CHECK(!PMPaperIsCustom(each));
    }
    CFArrayRef formats = NULL;
    CHECK(PMSessionCreatePageFormatList(session, generic, &formats) == 0 && CFArrayGetCount(formats) == 14);
    CFRelease(formats);
}

static void TestExtendedData(void) {
    PMPageFormat format = DefaultFormat();
    UInt32 size = 9;
    char buffer[9] = {0};
    CHECK(PMGetPageFormatExtendedData(format, 'abcd', &size, NULL) == kPMKeyNotFound && size == 0);
    CHECK(PMSetPageFormatExtendedData(format, 'abcd', 5, "hello") == 0);
    CHECK(PMGetPageFormatExtendedData(format, 'abcd', &size, NULL) == 0 && size == 5);
    size = 3;
    CHECK(PMGetPageFormatExtendedData(format, 'abcd', &size, buffer) == 0 && size == 5 && !strcmp(buffer, "hello"));
    CHECK(PMGetPageFormatExtendedData(format, 'abcd', NULL, buffer) == 0);
    PMRelease(format);
}

static void TestSettings(void) {
    PMPrintSettings settings = DefaultSettings();
    UInt32 first = 0, last = 0, number = 0;
    Boolean collate = 0;
    CHECK(PMGetCopies(settings, &number) == 0 && number == 1);
    CHECK(PMGetCollate(settings, &collate) == 0 && collate);
    CHECK(PMGetFirstPage(settings, &first) == 0 && first == 1 && PMGetLastPage(settings, &last) == 0 && last == INT32_MAX);
    CHECK(PMGetPageRange(settings, &first, &last) == 0 && first == 1 && last == INT32_MAX);
    CHECK(PMGetDuplex(settings, &number) == kPMKeyNotFound);

    CHECK(PMSetFirstPage(settings, 3, false) == 0 && PMSetLastPage(settings, 7, false) == 0);
    CHECK(PMSetPageRange(settings, 9, 2) == kPMValueOutOfRange);
    CHECK(PMSetPageRange(settings, 2, 5) == 0);
    CHECK(PMGetFirstPage(settings, &first) == 0 && first == 3 && PMGetLastPage(settings, &last) == 0 && last == 5);
    CHECK(PMSetLastPage(settings, 9, false) == kPMValueOutOfRange && PMSetFirstPage(settings, 1, false) == kPMValueOutOfRange);
    CHECK(PMSetPageRange(settings, 1, (UInt32)kPMPrintAllPages) == 0);
    CHECK(PMGetPageRange(settings, &first, &last) == 0 && last == INT32_MAX);

    // Copies can be locked, and set again; none at all is repaired by validation.
    Boolean changed = 9;
    CHECK(PMSetCopies(settings, 5, true) == 0 && PMSetCopies(settings, 0, false) == 0);
    CHECK(PMGetCopies(settings, &number) == 0 && number == 0);
    CHECK(PMSessionValidatePrintSettings(session, settings, &changed) == 0 && changed);
    CHECK(PMGetCopies(settings, &number) == 0 && number == 1);
    CHECK(PMSessionValidatePrintSettings(session, settings, &changed) == 0 && !changed);

    CFTypeRef value = (CFTypeRef)CFSTR("x");
    CHECK(PMPrintSettingsGetValue(settings, CFSTR("nope"), &value) == kPMKeyNotFound && !value);
    CHECK(PMPrintSettingsSetValue(settings, CFSTR("k"), CFSTR("v"), true) == 0);
    CHECK(PMPrintSettingsSetValue(settings, CFSTR("k"), CFSTR("w"), false) == 0);
    CHECK(PMPrintSettingsGetValue(settings, CFSTR("k"), &value) == 0 && [(__bridge id)value isEqual:@"w"]);
    CHECK(PMPrintSettingsSetValue(settings, CFSTR("k"), NULL, false) == 0);
    CHECK(PMPrintSettingsGetValue(settings, CFSTR("k"), &value) == kPMKeyNotFound);
    CHECK(PMPrintSettingsSetValue(settings, kPMCopiesKey, (__bridge CFTypeRef) @9, false) == 0);
    CHECK(PMGetCopies(settings, &number) == 0 && number == 9);
    CHECK(PMPrintSettingsSetValue(settings, kPMCopiesKey, CFSTR("x"), false) == 0);
    CHECK(PMGetCopies(settings, &number) == kPMInvalidType && number == 0);
    CFStringRef name = NULL;
    CHECK(PMPrintSettingsGetJobName(settings, &name) == kPMKeyNotFound && !name);
    CHECK(PMPrintSettingsSetJobName(settings, CFSTR("Job")) == 0);
    CHECK(PMPrintSettingsGetJobName(settings, &name) == 0 && [(__bridge id)name isEqual:@"Job"]);
    CFArrayRef keys = NULL;
    CHECK(PMPrintSettingsCopyKeys(settings, &keys) == 0);
    CHECK([CFBridgingRelease(keys) containsObject:@"com.apple.print.JobInfo.PMJobName"]);
    PMRelease(settings);
}

static void TestData(void) {
    PMPrintSettings settings = DefaultSettings();
    PMPageFormat format = DefaultFormat();
    CHECK(PMSetCopies(settings, 4, false) == 0 && PMSetScale(format, 50) == 0);
    for (PMDataFormat form = kPMDataFormatXMLDefault; form <= kPMDataFormatXMLCompressed; form++) {
        CFDataRef data = NULL;
        PMPrintSettings read = NULL;
        UInt32 copies = 0;
        CHECK(PMPrintSettingsCreateDataRepresentation(settings, &data, form) == 0 && data);
        CHECK(PMPrintSettingsCreateWithDataRepresentation(data, &read) == 0 && read);
        CHECK(PMGetCopies(read, &copies) == 0 && copies == 4);
        const UInt8 *bytes = CFDataGetBytePtr(data);
        CHECK(form == kPMDataFormatXMLCompressed ? bytes[0] == 0x78 && bytes[1] == 0x9c : !memcmp(bytes, "<?xml", 5));
        if (form != kPMDataFormatXMLCompressed) {
            NSDictionary *list = [NSPropertyListSerialization propertyListWithData:(__bridge NSData *)data options:0 format:NULL error:NULL];
            id entry = list[@"com.apple.print.PrintSettings.PMCopies"];
            NSDictionary *full = @{
                @"com.apple.print.ticket.creator" : @"com.apple.jobticket",
                @"com.apple.print.ticket.itemArray" :
                    @[ @{@"com.apple.print.PrintSettings.PMCopies" : @4, @"com.apple.print.ticket.stateFlag" : @0} ]
            };
            CHECK([entry isEqual:form == kPMDataFormatXMLDefault ? full : @4]);
            CHECK([list[@"com.apple.print.ticket.APIVersion"] isEqual:form == kPMDataFormatXMLDefault ? @"00.20" : @"01.00"]);
        }
        CFRelease(data);
        PMRelease(read);

        PMPageFormat other = NULL;
        double scale = 0;
        CHECK(PMPageFormatCreateDataRepresentation(format, &data, form) == 0 && data);
        CHECK(PMPageFormatCreateWithDataRepresentation(data, &other) == 0 && other);
        CHECK(PMGetScale(other, &scale) == 0 && scale == 50);
        CHECK(RectIs(PMGetUnadjustedPageRect, other, 0, 0, 734, 576));
        CFRelease(data);
        PMRelease(other);
    }
    CFDataRef data = NULL;
    PMPrintSettings read = NULL;
    CHECK(PMPrintSettingsCreateDataRepresentation(settings, &data, (PMDataFormat)3) == kPMInvalidParameter);
    CHECK(PMPrintSettingsCreateWithDataRepresentation((__bridge CFDataRef)[@"junk" dataUsingEncoding:NSUTF8StringEncoding], &read) ==
        kPMGeneralError);
    PMRelease(settings);
    PMRelease(format);
}

static NSString *Options(PMPrintSettings settings, PMPageFormat format) {
    char *line = NULL;
    OSStatus status = format ? PMPrintSettingsToOptionsWithPrinterAndPageFormat(settings, generic, format, &line)
                             : PMPrintSettingsToOptions(settings, &line);
    CHECK(status == 0 && line);
    NSString *result = @(line ?: "");
    free(line);
    return result;
}

static void TestOptions(void) {
    PMPrintSettings settings = DefaultSettings();
    CHECK([Options(settings, NULL) containsString:@" collate=False "]);
    CHECK(PMSetCopies(settings, 3, false) == 0 && PMSetDuplex(settings, kPMDuplexTumble) == 0);
    CHECK(PMPrintSettingsSetValue(settings, CFSTR("custom"), CFSTR("va lue"), false) == 0);
    CHECK(PMPrintSettingsSetValue(settings, CFSTR("list"), (__bridge CFTypeRef) @[ @"it's", @YES, @1.5 ], false) == 0);
    CHECK(PMPrintSettingsSetValue(settings, CFSTR("map"), (__bridge CFTypeRef) @{@"x" : @7}, false) == 0);
    CHECK(PMPrintSettingsSetValue(settings, CFSTR("raw"), (__bridge CFTypeRef)[NSData dataWithBytes:"ab" length:2], false) == 0);
    NSString *line = Options(settings, NULL);
    for (NSString *option in @[
             @"AP_D_InputSlot= ", @" collate=True ", @" copies=3 ", @" sides=two-sided-short-edge ", @" custom='va lue' ",
             @" list..a.0=it's ", @" list..a.1..b.=True ", @" list..a.2..n.=1.5 ", @" map..d.x..n.=7 ", @" raw..D.=6162 ",
             @" pserrorhandler-requested=standard ", @" com.apple.print.PrintSettings.PMPageRange..a.1..n.=2147483647 "
         ])
        CHECK([line containsString:option]);
    CHECK(![line containsString:@"media="]);

    PMPageFormat format = DefaultFormat();
    CHECK([Options(settings, format) containsString:@" media=Letter "]);
    CHECK(![Options(settings, format) containsString:@"orientation-requested"]);
    NSArray *numbers = @[ @"5", @"6", @"4" ];
    for (PMOrientation orientation = kPMLandscape; orientation <= kPMReverseLandscape; orientation++) {
        CHECK(PMSetOrientation(format, orientation, false) == 0);
        NSString *option = [NSString stringWithFormat:@" orientation-requested=%@ ", numbers[orientation - 2]];
        CHECK([Options(settings, format) containsString:option]);
    }
    PMRelease(format);
    PMPaperMargins margins = {0};
    PMPaper paper = NULL;
    CHECK(PMPaperCreateCustom(generic, CFSTR("i"), CFSTR("n"), 300, 500.5, &margins, &paper) == 0);
    CHECK(PMCreatePageFormatWithPMPaper(&format, paper) == 0);
    CHECK([Options(settings, format) containsString:@" media=Custom.300.00x500.50 "]);
    PMRelease(paper);
    PMRelease(format);
    PMRelease(settings);
}

static void TestSessionData(void) {
    CFTypeRef value = (CFTypeRef)CFSTR("x");
    CHECK(PMSessionGetDataFromSession(session, CFSTR("k"), &value) == kPMNoSuchEntry && !value);
    CHECK(PMSessionSetDataInSession(session, CFSTR("k"), CFSTR("v")) == 0);
    CHECK(PMSessionGetDataFromSession(session, CFSTR("k"), &value) == 0 && [(__bridge id)value isEqual:@"v"]);
    CHECK(PMSessionError(session) == 0 && PMSessionSetError(session, -5) == 0 && PMSessionError(session) == -5);
    CHECK(PMSessionSetError(session, 0) == 0);
    CFArrayRef list = NULL;
    CHECK(PMSessionCopyOutputFormatList(session, kPMDestinationFile, &list) == 0);
    CHECK(([CFBridgingRelease(list) isEqual:@[ @"application/pdf", @"application/postscript" ]]));
    CHECK(PMSessionCopyOutputFormatList(session, kPMDestinationPreview, &list) == 0);
    CHECK([CFBridgingRelease(list) isEqual:@[ @"application/pdf" ]]);
    CHECK(PMSessionCopyOutputFormatList(session, kPMDestinationFax, &list) == kPMNotImplemented && !list);
    CHECK(PMSessionCopyOutputFormatList(session, 6, &list) == kPMValueOutOfRange && !list);
}

static void TestDocument(void) {
    PMPrintSettings settings = DefaultSettings();
    PMPageFormat format = DefaultFormat();
    PMDestinationType type = 0;
    CFStringRef kind = NULL;
    CFURLRef location = NULL;
    CHECK(PMSessionGetDestinationType(session, settings, &type) == 0 && type == kPMDestinationPrinter);
    CHECK(PMSessionCopyDestinationFormat(session, settings, &kind) == 0 && !kind);
    CHECK(PMSessionCopyDestinationLocation(session, settings, &location) == 0 && !location);
    NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:[NSUUID.UUID.UUIDString stringByAppendingString:@" a.pdf"]];
    NSURL *url = [NSURL fileURLWithPath:path];
    CHECK(PMSessionSetDestination(session, settings, kPMDestinationFile, kPMDocumentFormatPDF, (__bridge CFURLRef)url) == 0);
    CHECK(PMSessionGetDestinationType(session, settings, &type) == 0 && type == kPMDestinationFile);
    CHECK(PMSessionCopyDestinationFormat(session, settings, &kind) == 0 && [CFBridgingRelease(kind) isEqual:@"application/pdf"]);
    CHECK(PMSessionCopyDestinationLocation(session, settings, &location) == 0 && [[CFBridgingRelease(location) path] isEqual:path]);

    CGContextRef context = NULL;
    CHECK(PMSessionGetCGGraphicsContext(session, &context) == kPMOutOfScope && !context);
    CHECK(PMSessionBeginPageNoDialog(session, format, NULL) == kPMOutOfScope);
    CHECK(PMSessionEndPageNoDialog(session) == kPMOutOfScope && PMSessionEndDocumentNoDialog(session) == kPMOutOfScope);
    CHECK(PMSessionSetError(session, kPMCancel) == 0);
    CHECK(PMSessionBeginCGDocumentNoDialog(session, settings, format) == 0 && PMSessionError(session) == 0);
    CHECK(PMSessionBeginCGDocumentNoDialog(session, settings, format) == kPMOutOfScope);
    CHECK(PMSessionGetCGGraphicsContext(session, &context) == kPMOutOfScope && !context);
    CHECK(PMSessionBeginPageNoDialog(session, format, NULL) == 0);
    CHECK(PMSessionBeginPageNoDialog(session, format, NULL) == kPMOutOfScope);
    CHECK(PMSessionGetCGGraphicsContext(session, &context) == 0 && context);
    if (context) {
        CHECK(CGAffineTransformIsIdentity(CGContextGetCTM(context)));
        CGContextFillRect(context, CGRectMake(0, 0, 100, 50));
    }
    CHECK(PMSessionEndDocumentNoDialog(session) == kPMOutOfScope);
    CHECK(PMSessionEndPageNoDialog(session) == 0);
    // The sheet is turned but not scaled, a frame makes no difference.
    PMRect frame = {0, 0, 200, 100};
    CHECK(PMSetOrientation(format, kPMLandscape, false) == 0 && PMSetScale(format, 50) == 0);
    CHECK(PMSessionValidatePageFormat(session, format, NULL) == 0);
    CHECK(PMSessionBeginPageNoDialog(session, format, &frame) == 0 && PMSessionEndPageNoDialog(session) == 0);
    CHECK(PMSessionEndDocumentNoDialog(session) == 0);
    CGPDFDocumentRef document = CGPDFDocumentCreateWithURL((__bridge CFURLRef)url);
    CHECK(document && CGPDFDocumentGetNumberOfPages(document) == 2);
    if (document) {
        CHECK(CGRectEqualToRect(CGPDFPageGetBoxRect(CGPDFDocumentGetPage(document, 1), kCGPDFMediaBox), CGRectMake(0, 0, 612, 792)));
        CHECK(CGRectEqualToRect(CGPDFPageGetBoxRect(CGPDFDocumentGetPage(document, 2), kCGPDFMediaBox), CGRectMake(0, 0, 792, 612)));
        CGPDFDocumentRelease(document);
    }

    // Another error stops no page and comes back at the end, and there is no file then.
    CHECK(PMSessionBeginCGDocumentNoDialog(session, settings, format) == 0 && PMSessionSetError(session, -5) == 0);
    CHECK(PMSessionBeginPageNoDialog(session, format, NULL) == 0 && PMSessionEndPageNoDialog(session) == 0);
    CHECK(PMSessionEndDocumentNoDialog(session) == -5 && PMSessionError(session) == -5);
    CHECK(PMSessionEndDocumentNoDialog(session) == kPMOutOfScope);
    CHECK(![NSFileManager.defaultManager fileExistsAtPath:path]);

    // Cancelling stops every page after it, and the document ends even with a page open.
    CHECK(PMSessionBeginCGDocumentNoDialog(session, settings, format) == 0);
    CHECK(PMSessionBeginPageNoDialog(session, format, NULL) == 0 && PMSessionSetError(session, kPMCancel) == 0);
    CHECK(PMSessionEndPageNoDialog(session) == kPMCancel && PMSessionBeginPageNoDialog(session, format, NULL) == kPMCancel);
    CHECK(PMSessionEndDocumentNoDialog(session) == kPMCancel && PMSessionEndDocumentNoDialog(session) == kPMCancel);
    CHECK(PMSessionSetError(session, 0) == 0 && PMSessionEndDocumentNoDialog(session) == kPMOutOfScope);
    CHECK(![NSFileManager.defaultManager fileExistsAtPath:path]);

    [NSFileManager.defaultManager removeItemAtPath:path error:NULL];
    PMRelease(format);
    PMRelease(settings);
}

static void TestGenericPrinter(void) {
    CHECK([(__bridge id)PMPrinterGetID(generic) isEqual:@" "] && [(__bridge id)PMPrinterGetName(generic) isEqual:@" "]);
    CHECK(!PMPrinterGetLocation(generic));
    UInt32 count = 0;
    PMResolution resolution = {0};
    CHECK(PMPrinterGetPrinterResolutionCount(generic, &count) == 0 && count == 1);
    CHECK(PMPrinterGetIndexedPrinterResolution(generic, 1, &resolution) == 0 && resolution.hRes == 300 && resolution.vRes == 300);
    CHECK(PMPrinterGetIndexedPrinterResolution(generic, 0, &resolution) == kPMValueOutOfRange && resolution.hRes == 72);
    PMPrintSettings settings = DefaultSettings();
    resolution = (PMResolution){300, 300};
    CHECK(PMPrinterSetOutputResolution(generic, settings, &resolution) == 0);
    CFTypeRef value = NULL;
    CHECK(PMPrintSettingsGetValue(settings, CFSTR("Resolution"), &value) == 0 && [(__bridge id)value isEqual:@"300dpi"]);
    CHECK(PMPrinterGetOutputResolution(generic, settings, &resolution) == kPMKeyNotFound && resolution.hRes == 0);
    CFArrayRef list = NULL;
    CHECK(PMPrinterGetMimeTypes(generic, settings, &list) == 0 && CFArrayGetCount(list) == 0);
    PMRelease(settings);

    Boolean first = 9, second = 9;
    CHECK(PMPrinterGetCommInfo(generic, &first, &second) == 0 && !first && !second);
    CHECK(PMPrinterIsPostScriptPrinter(generic, &first) == 0 && !first && PMPrinterIsRemote(generic, &second) == 0 && !second);
    CHECK(!PMPrinterIsDefault(generic) && PMPrinterIsFavorite(generic) && PMPrinterIsPostScriptCapable(generic));
    VersRec version = {0};
    CHECK(PMPrinterGetDriverReleaseInfo(generic, &version) == 0);
    CHECK(version.numericVersion.majorRev == 1 && version.numericVersion.minorAndBugRev == 0 && version.numericVersion.stage == 0x80);
    PMLanguageInfo language = {{0}};
    CHECK(PMPrinterGetLanguageInfo(generic, &language) == 0);
    CHECK(!memcmp(language.level, "\0013", 2) && !memcmp(language.version, "\0103011.104", 9) && !memcmp(language.release, "\0010", 2));
    CFStringRef text = NULL;
    PMPrinterState state = 9;
    CFURLRef address = NULL;
    CHECK(PMPrinterGetMakeAndModelName(generic, &text) == 1030 && !text);
    CHECK(PMPrinterCopyHostName(generic, &text) == 1030 && !text);
    CHECK(PMPrinterCopyDeviceURI(generic, &address) == 1030 && !address);
    CHECK(PMPrinterGetState(generic, &state) == 1030 && state == 0);
    CFDictionaryRef known = NULL;
    CHECK(PMPrinterCopyState(generic, &known) == 0 && [CFBridgingRelease(known) count] == 0);
    CHECK(PMPrinterCopyPresets(generic, &list) == 0 && [CFBridgingRelease(list) count] == 0);
    CHECK(!PMPrinterCreateFromPrinterID(CFSTR("no such printer")));
}

static void TestDescriptions(void) {
    CFArrayRef list = NULL;
    CHECK(PMCopyAvailablePPDs(kAllPPDDomains, &list) == 0 && list);
    CFRelease(list);
    CHECK(PMCopyAvailablePPDs(0, &list) == kPMNotImplemented && PMCopyAvailablePPDs(kNetworkPPDDomain, &list) == kPMNotImplemented);
    CFURLRef missing = (__bridge CFURLRef)[NSURL fileURLWithPath:@"/nonexistent.ppd"], localized = NULL;
    CFDataRef data = NULL;
    CHECK(PMCopyLocalizedPPD(missing, &localized) == 0 && localized);
    CFRelease(localized);
    CHECK(PMCopyPPDData(missing, &data) == -1 && !data);
    CHECK(PMWorkflowCopyItems(&list) == 0 && list);
    CFRelease(list);
}

#ifndef SYSTEM
/// What holds where there are no printers.
static void TestNoPrinters(void) {
    PMPrintSession other = NULL;
    PMPrinter printer = generic;
    CFArrayRef list = NULL;
    CFIndex index = 9;
    CHECK(PMCreateSession(&other) == 0);
    CHECK(PMSessionGetCurrentPrinter(other, &printer) == kPMNoDefaultPrinter && !printer);
    CHECK(PMSessionCreatePrinterList(other, &list, &index, &printer) == 0 && index == -1 && !printer);
    CHECK([CFBridgingRelease(list) count] == 0);
    CHECK(PMServerCreatePrinterList(kPMServerLocal, &list) == 0 && [CFBridgingRelease(list) count] == 0);
    CHECK(PMSessionSetCurrentPMPrinter(other, generic) == 0);
    CHECK(PMSessionGetCurrentPrinter(other, &printer) == 0 && printer == generic);

    // A document for a printer can't start, and the session holds the reason.
    PMPrintSettings settings = DefaultSettings();
    PMPageFormat format = DefaultFormat();
    CHECK(PMSessionBeginCGDocumentNoDialog(other, settings, format) == kPMNoDefaultPrinter);
    CHECK(PMSessionError(other) == kPMNoDefaultPrinter && PMSessionEndDocumentNoDialog(other) == kPMOutOfScope);
    CHECK(PMSessionSetDestination(other, settings, kPMDestinationFile, kPMDocumentFormatPostScript, NULL) == 0);
    CHECK(PMSessionBeginCGDocumentNoDialog(other, settings, format) == kPMNotImplemented);
    CFURLRef file = (__bridge CFURLRef)[NSURL fileURLWithPath:@"/nonexistent/a.pdf"];
    CHECK(PMPrinterPrintWithFile(generic, settings, format, NULL, file) == kPMNotImplemented);
    CHECK(PMPrinterSendCommand(generic, CFSTR("c"), NULL, NULL) == kPMNotImplemented);
    CHECK(PMPrinterSetDefault(generic) == kPMInvalidPrinter);
    CHECK(PMWorkflowSubmitPDFWithSettings(file, settings, file) == kPMNotImplemented);
    PMRelease(settings);
    PMRelease(format);
    PMRelease(other);
}
#endif

int main(void) {
    @autoreleasepool {
        CHECK(PMCreateSession(&session) == 0 && session);
        CHECK(PMCreateGenericPrinter(&generic) == 0 && generic);
        CHECK(PMSessionSetCurrentPMPrinter(session, generic) == 0);
        TestEmptyObjects();
        TestMissingArguments();
        TestPageFormat();
        TestPapers();
        TestExtendedData();
        TestSettings();
        TestData();
        TestOptions();
        TestSessionData();
        TestDocument();
        TestGenericPrinter();
        TestDescriptions();
#ifndef SYSTEM
        TestNoPrinters();
#endif
        PMRelease(generic);
        PMRelease(session);
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures ? 1 : 0;
}
