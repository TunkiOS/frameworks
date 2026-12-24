#!/usr/bin/env python3
"""Patch PureDarwin's Foundation headers, in place, where Swift needs the
macOS SDK's declaration forms. Darwin-sysroot.sh runs it on the sysroot's
Foundation headers; Scripts/foundation-apinotes.py runs it on its copy of
them, so that the API notes it writes are for the headers as installed.

- NSGeometry.h leaves CoreGraphics out of Swift's view, as the SDK's does:
  with it, the CoreGraphics overlay and Foundation would import each other.
- NSStringEncoding is NSUInteger, and its encodings constants of that type,
  rather than an enum of its own: String.Encoding's raw values are UInt.
- A forward declaration (@class) of a class PureDarwin declares with type
  parameters (NSArray<ObjectType>) carries them, so that a header which
  only forward-declares NSArray can still be given the SDK's
  NSArray<NSString *> * types by the API notes.
- NSCoder's requiresSecureCoding, and NSKeyedUnarchiver's with its setter,
  are properties of the classes themselves, as in the SDK. Swift imports a
  subclass's read-write property over a read-only one of its superclass's
  as read-only when either is declared in a category, as the sysroot's
  additions would.
- Foundation.h ends by including the sysroot's additions, where they are
  installed: a source compiled without modules gets them, and the SDK's
  macros among them, as one that imports the module does.

Each change is made once: a header that has it already is left alone.

usage: foundation-headers.py FOUNDATION_HEADERS_DIRECTORY
"""
import os, re, sys


def replace_once(path, old, new, done):
    text = open(path).read()
    if done in text:
        return
    if text.count(old) != 1:
        sys.exit(f'{path}: no {old!r} to patch')
    write(path, text.replace(old, new))


def write(path, text):
    # Replaced, not written through: the header may be a link into a store.
    with open(path + '.new', 'w') as f:
        f.write(text)
    os.replace(path + '.new', path)


def parameterize_forward_declarations(headers):
    """Give each @class of a parameterized class its type parameters."""
    files = [os.path.join(headers, f) for f in sorted(os.listdir(headers)) if f.endswith('.h')]
    params = {}
    for path in files:
        for m in re.finditer(r'@interface\s+(\w+)\s*<([^<>]*)>\s*:', open(path).read()):
            params.setdefault(m.group(1), re.sub(r'\s+', ' ', m.group(2).strip()))

    def entry(name):
        name = name.strip()
        return '%s<%s>' % (name, params[name]) if name in params else name

    def statement(m):
        if '<' in m.group(1):
            return m.group(0)
        return '@class %s;' % ', '.join(entry(n) for n in m.group(1).split(','))
    for path in files:
        text = open(path).read()
        patched = re.sub(r'@class\s+([\w\s,]+);', statement, text)
        if patched != text:
            write(path, patched)


def patch(headers):
    replace_once(os.path.join(headers, 'NSGeometry.h'),
                 '#if __has_include(<CoreGraphics/CGGeometry.h>)\n',
                 '#if __has_include(<CoreGraphics/CGGeometry.h>) && !defined(__swift__)\n',
                 '<CoreGraphics/CGGeometry.h>) && !defined(__swift__)')
    replace_once(os.path.join(headers, 'NSString.h'),
                 'typedef NS_ENUM(NSUInteger, NSStringEncoding) {\n',
                 'typedef NSUInteger NSStringEncoding;\nenum : NSStringEncoding {\n',
                 'typedef NSUInteger NSStringEncoding;')
    replace_once(os.path.join(headers, 'NSCoder.h'),
                 '- (BOOL)requiresSecureCoding;\n',
                 '@property (readonly) BOOL requiresSecureCoding;\n',
                 '@property (readonly) BOOL requiresSecureCoding;')
    replace_once(os.path.join(headers, 'NSKeyedUnarchiver.h'),
                 '- (BOOL)requiresSecureCoding;\n- (void)setRequiresSecureCoding:(BOOL)flag;\n',
                 '@property BOOL requiresSecureCoding;\n',
                 '@property BOOL requiresSecureCoding;')
    parameterize_forward_declarations(headers)
    umbrella = os.path.join(headers, 'Foundation.h')
    additions = '#import <Foundation/_Foundation_sysroot_additions.h>\n'
    if os.path.exists(os.path.join(headers, '_Foundation_sysroot_additions.h')):
        text = open(umbrella).read()
        if additions not in text:
            write(umbrella, text.rstrip('\n') + '\n\n' + additions)


if __name__ == '__main__':
    patch(sys.argv[1])
