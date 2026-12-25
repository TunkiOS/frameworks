/* The inline functions of <CoreFoundation/CFString.h>: reading a string one
   character at a time through a small buffer, and UTF-16 surrogates. */
#ifndef _SYSROOT_INLINES_COREFOUNDATION_CFSTRING_H_
#define _SYSROOT_INLINES_COREFOUNDATION_CFSTRING_H_

/* Prepare to read range of str. A string that can show its characters
   directly is read in place; bufferedRangeStart and bufferedRangeEnd
   delimit, from the start of the range, what buffer holds of another. */
CF_INLINE void CFStringInitInlineBuffer(CFStringRef str, CFStringInlineBuffer *buf, CFRange range) {
    const UniChar *characters = CFStringGetCharactersPtr(str);
    buf->theString = str;
    buf->rangeToBuffer = range;
    buf->directUniCharBuffer = characters;
    buf->directCStringBuffer = characters ? NULL : CFStringGetCStringPtr(str, kCFStringEncodingASCII);
    buf->bufferedRangeStart = 0;
    buf->bufferedRangeEnd = 0;
}

/* The character at idx in the range; 0 outside it. */
CF_INLINE UniChar CFStringGetCharacterFromInlineBuffer(CFStringInlineBuffer *buf, CFIndex idx) {
    if (idx < 0 || idx >= buf->rangeToBuffer.length) return 0;
    if (buf->directUniCharBuffer) return buf->directUniCharBuffer[buf->rangeToBuffer.location + idx];
    if (buf->directCStringBuffer) return (UniChar)buf->directCStringBuffer[buf->rangeToBuffer.location + idx];
    if (idx < buf->bufferedRangeStart || idx >= buf->bufferedRangeEnd) {
        /* Read the whole block idx is in, which serves reading backwards as
           well as forwards. */
        CFIndex start = idx - idx % __kCFStringInlineBufferLength;
        CFIndex left = buf->rangeToBuffer.length - start;
        CFIndex count = left < __kCFStringInlineBufferLength ? left : __kCFStringInlineBufferLength;
        CFStringGetCharacters(buf->theString, CFRangeMake(buf->rangeToBuffer.location + start, count), buf->buffer);
        buf->bufferedRangeStart = start;
        buf->bufferedRangeEnd = start + count;
    }
    return buf->buffer[idx - buf->bufferedRangeStart];
}

/* UTF-16 writes a character beyond U+FFFF as two units, 0xD800 to 0xDBFF
   with the upper ten bits and 0xDC00 to 0xDFFF with the lower ten of its
   distance from U+10000 (RFC 2781). */
CF_INLINE Boolean CFStringIsSurrogateHighCharacter(UniChar character) {
    return (character & 0xFC00) == 0xD800;
}

CF_INLINE Boolean CFStringIsSurrogateLowCharacter(UniChar character) {
    return (character & 0xFC00) == 0xDC00;
}

CF_INLINE UTF32Char CFStringGetLongCharacterForSurrogatePair(UniChar surrogateHigh, UniChar surrogateLow) {
    return 0x10000 + (((UTF32Char)surrogateHigh - 0xD800) << 10) + ((UTF32Char)surrogateLow - 0xDC00);
}

/* Writes one unit or two, and is true for two. */
CF_INLINE Boolean CFStringGetSurrogatePairForLongCharacter(UTF32Char character, UniChar *surrogates) {
    if (character < 0x10000) {
        surrogates[0] = (UniChar)character;
        return false;
    }
    surrogates[0] = (UniChar)(0xD800 | ((character - 0x10000) >> 10));
    surrogates[1] = (UniChar)(0xDC00 | ((character - 0x10000) & 0x3FF));
    return true;
}

#endif
