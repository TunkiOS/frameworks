/* All of Core Foundation that this sysroot declares. See "Core Foundation"
 * in Apple's documentation. */
#ifndef _SYSROOT_COREFOUNDATION_H
#define _SYSROOT_COREFOUNDATION_H

/* The C library, which programs that include only this header count on. */
#include <assert.h>
#include <ctype.h>
#include <errno.h>
#include <float.h>
#include <inttypes.h>
#include <limits.h>
#include <locale.h>
#include <math.h>
#include <setjmp.h>
#include <signal.h>
#include <stdarg.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

/* Dispatch, whose queues programs name with this header alone too. */
#include <dispatch/dispatch.h>

#include <CoreFoundation/CFAvailability.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFByteOrder.h>
#include <CoreFoundation/CFCGTypes.h>

/* Collections. */
#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFBag.h>
#include <CoreFoundation/CFBinaryHeap.h>
#include <CoreFoundation/CFBitVector.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFSet.h>
#include <CoreFoundation/CFTree.h>

/* Values. */
#include <CoreFoundation/CFAttributedString.h>
#include <CoreFoundation/CFCharacterSet.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFError.h>
#include <CoreFoundation/CFNumber.h>
#include <CoreFoundation/CFString.h>
#include <CoreFoundation/CFStringEncodingExt.h>
#include <CoreFoundation/CFStringTokenizer.h>
#include <CoreFoundation/CFURL.h>
#include <CoreFoundation/CFUUID.h>

/* Time and places. */
#include <CoreFoundation/CFCalendar.h>
#include <CoreFoundation/CFDate.h>
#include <CoreFoundation/CFDateFormatter.h>
#include <CoreFoundation/CFLocale.h>
#include <CoreFoundation/CFNumberFormatter.h>
#include <CoreFoundation/CFTimeZone.h>

/* Files, streams and messages. */
#include <CoreFoundation/CFFileDescriptor.h>
#include <CoreFoundation/CFFileSecurity.h>
#include <CoreFoundation/CFMachPort.h>
#include <CoreFoundation/CFMessagePort.h>
#include <CoreFoundation/CFSocket.h>
#include <CoreFoundation/CFStream.h>
#include <CoreFoundation/CFURLAccess.h>
#include <CoreFoundation/CFURLEnumerator.h>
#include <CoreFoundation/CFUtilities.h>

/* XML. */
#include <CoreFoundation/CFXMLNode.h>
#include <CoreFoundation/CFXMLParser.h>

/* Programs. */
#include <CoreFoundation/CFBundle.h>
#include <CoreFoundation/CFNotificationCenter.h>
#include <CoreFoundation/CFPlugIn.h>
#include <CoreFoundation/CFPreferences.h>
#include <CoreFoundation/CFPropertyList.h>
#include <CoreFoundation/CFRunLoop.h>
#include <CoreFoundation/CFUserNotification.h>

#endif
