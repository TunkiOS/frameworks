// The constants QuickLook exports, with the values the installed library holds.
#import <QuickLook/QuickLook.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"ApplicationServices\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"ImageIO\"");

const CFStringRef kQLPreviewContentIDScheme = CFSTR("cid");
const CFStringRef kQLPreviewOptionCursorKey = CFSTR("Cursor");
const CFStringRef kQLPreviewPropertyAttachmentDataKey = CFSTR("AttachmentData");
const CFStringRef kQLPreviewPropertyAttachmentsKey = CFSTR("Attachments");
const CFStringRef kQLPreviewPropertyBaseBundlePathKey = CFSTR("BaseBundlePath");
const CFStringRef kQLPreviewPropertyCursorKey = CFSTR("Cursor");
const CFStringRef kQLPreviewPropertyDisplayNameKey = CFSTR("DisplayName");
const CFStringRef kQLPreviewPropertyHeightKey = CFSTR("Height");
const CFStringRef kQLPreviewPropertyMIMETypeKey = CFSTR("MimeType");
const CFStringRef kQLPreviewPropertyPDFStyleKey = CFSTR("PDFStyle");
const CFStringRef kQLPreviewPropertyStringEncodingKey = CFSTR("StringEncoding");
const CFStringRef kQLPreviewPropertyTextEncodingNameKey = CFSTR("TextEncoding");
const CFStringRef kQLPreviewPropertyWidthKey = CFSTR("Width");
const CFStringRef kQLThumbnailOptionIconModeKey = CFSTR("IconMode");
const CFStringRef kQLThumbnailOptionScaleFactorKey = CFSTR("QLThumbnailOptionScaleFactor");
const CFStringRef kQLThumbnailPropertyBadgeImageKey = CFSTR("Badge");
const CFStringRef kQLThumbnailPropertyBaseBundlePathKey = CFSTR("BaseBundlePath");
const CFStringRef kQLThumbnailPropertyExtensionKey = CFSTR("Extension");
