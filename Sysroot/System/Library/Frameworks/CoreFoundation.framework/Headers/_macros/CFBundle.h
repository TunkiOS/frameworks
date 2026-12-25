/* Localized strings of the main bundle or another one, for <CoreFoundation/CFBundle.h>.
   The comment is for the tools that collect strings from sources. */
#ifndef _SYSROOT_MACROS_COREFOUNDATION_CFBUNDLE_H_
#define _SYSROOT_MACROS_COREFOUNDATION_CFBUNDLE_H_

#define CFCopyLocalizedString(key, comment) \
    CFBundleCopyLocalizedString(CFBundleGetMainBundle(), (key), (key), NULL)
#define CFCopyLocalizedStringFromTable(key, tbl, comment) \
    CFBundleCopyLocalizedString(CFBundleGetMainBundle(), (key), (key), (tbl))
#define CFCopyLocalizedStringFromTableInBundle(key, tbl, bundle, comment) \
    CFBundleCopyLocalizedString((bundle), (key), (key), (tbl))
#define CFCopyLocalizedStringWithDefaultValue(key, tbl, bundle, value, comment) \
    CFBundleCopyLocalizedString((bundle), (key), (value), (tbl))

#endif
