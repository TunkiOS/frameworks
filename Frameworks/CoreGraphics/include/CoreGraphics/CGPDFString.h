#pragma once
#include <CoreGraphics/CGPDFObject.h>
#include <CoreFoundation/CFDate.h>
#include <CoreFoundation/CFString.h>

CF_IMPLICIT_BRIDGING_ENABLED

/// A string's bytes read as text, in PDF's own encoding or UTF-16.
CG_EXTERN CFStringRef _Nullable CGPDFStringCopyTextString(CGPDFStringRef _Nonnull string) API_AVAILABLE(macos(10.3), ios(2.0));
/// A string's bytes read as a date; null if they are none.
CG_EXTERN CFDateRef _Nullable CGPDFStringCopyDate(CGPDFStringRef _Nonnull string) API_AVAILABLE(macos(10.4), ios(2.0));

CF_IMPLICIT_BRIDGING_DISABLED
