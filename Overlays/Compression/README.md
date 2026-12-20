# Compression

The Swift overlay of `libcompression`: `OutputFilter` and `InputFilter`,
streaming filters that compress or decompress data as it is written or
read, with `Algorithm` (LZFSE, zlib, LZ4, LZMA, LZBITMAP and Brotli),
`FilterOperation` and `FilterError`. Its declarations are the module's
public API and binary interface, which programs built against the SDK link
to; the code behind them is this project's own, a thin layer over the C
library's `compression_stream` functions.

It is compiled as the module `Compression` over the SDK's headers and
linked with `-lcompression`:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh Compression <output directory>

which writes `libswiftCompression.dylib`, installed as
`/usr/lib/swift/libswiftCompression.dylib`.

How it works:

- A private `Stream` owns one `compression_stream` and the buffer it writes
  into. It feeds the stream the bytes it is given and hands each full or
  final buffer on.
- `OutputFilter` passes what is written to it through the stream and calls
  the output closure for each piece, then with nil once after the last.
  Writing nil or no bytes, or calling `finalize()`, finishes it.
- `InputFilter` asks its closure for more input as `readData(ofLength:)`
  needs it, and returns the stream's output in the sizes asked for, then nil.
- Corrupt input throws `FilterError.invalidData`; use after finalizing, or a
  stream that cannot be made, throws `invalidState`.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftCompression.tbd` and finds nothing missing.
