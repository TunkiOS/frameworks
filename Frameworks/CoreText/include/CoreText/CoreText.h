/// CoreText: text layout and fonts.
#ifndef __CORETEXT__
#define __CORETEXT__
#include <CoreText/CTFont.h>
#include <CoreText/CTFontCollection.h>
#include <CoreText/CTFontDescriptor.h>
#include <CoreText/CTFontManager.h>
#include <CoreText/CTFontTraits.h>
#include <CoreText/CTFrame.h>
#include <CoreText/CTFramesetter.h>
#include <CoreText/CTGlyphInfo.h>
#include <CoreText/CTLine.h>
#include <CoreText/CTParagraphStyle.h>
#include <CoreText/CTRubyAnnotation.h>
#include <CoreText/CTRun.h>
#include <CoreText/CTRunDelegate.h>
#include <CoreText/CTStringAttributes.h>
#include <CoreText/CTTextTab.h>
#include <CoreText/CTTypesetter.h>
#include <CoreText/SFNTLayoutTypes.h>
#include <CoreText/SFNTTypes.h>
CF_EXTERN_C_BEGIN
/// The version of Core Text in use, as one of the `kCTVersionNumber` values.
CT_EXPORT uint32_t CTGetCoreTextVersion(void)
    CT_DEPRECATED("Use -[NSProcessInfo operatingSystemVersion]", macos(10.5, 11.0), ios(3.2, 14.0), watchos(2.0, 7.0), tvos(9.0, 14.0));

/// Core Text's version in macOS 10.5.
#define kCTVersionNumber10_5 0x00020000
/// Core Text's version in macOS 10.5.2.
#define kCTVersionNumber10_5_2 0x00020001
/// Core Text's version in macOS 10.5.3.
#define kCTVersionNumber10_5_3 0x00020002
/// Core Text's version in macOS 10.5.5.
#define kCTVersionNumber10_5_5 0x00020003
/// Core Text's version in macOS 10.6.
#define kCTVersionNumber10_6 0x00030000
/// Core Text's version in macOS 10.7.
#define kCTVersionNumber10_7 0x00040000
/// Core Text's version in macOS 10.8.
#define kCTVersionNumber10_8 0x00050000
/// Core Text's version in macOS 10.9.
#define kCTVersionNumber10_9 0x00060000
/// Core Text's version in macOS 10.10.
#define kCTVersionNumber10_10 0x00070000
/// Core Text's version in macOS 10.11.
#define kCTVersionNumber10_11 0x00080000
/// Core Text's version in macOS 10.12.
#define kCTVersionNumber10_12 0x00090000
/// Core Text's version in macOS 10.13.
#define kCTVersionNumber10_13 0x000A0000
/// Core Text's version in macOS 10.14.
#define kCTVersionNumber10_14 0x000B0000
/// Core Text's version in macOS 10.15.
#define kCTVersionNumber10_15 0x000C0000
/// Core Text's version in macOS 11.0.
#define kCTVersionNumber11_0 0x000D0000
CF_EXTERN_C_END
#endif
