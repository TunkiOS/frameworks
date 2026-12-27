# A Linux image that builds this repository's Darwin binaries without Xcode.
#
# swift.org's Linux toolchain supplies swiftc and clang, which emit Mach-O for
# every Darwin target. cctools-port supplies ld64 (built with libtapi, so it
# reads .tbd stubs), lipo, otool, install_name_tool and codesign_allocate.
# Both are fetched at pinned tags and built here; nothing from them is kept
# in this repository. The Darwin sysroot to build against comes from
# Scripts/darwin-sysroot.sh and is mounted at run time.
#
#   docker build -t darwin-cross Docker/darwin-cross
#   docker run --rm -v "$PWD:/src" -w /src \
#       -e DARWIN_SYSROOT=/src/.build/darwin-sysroot/MacOSX.sdk darwin-cross \
#       Scripts/build-implemented-framework.sh BackgroundTasks
ARG SWIFT_IMAGE=swift:6.4.4
FROM ${SWIFT_IMAGE}

ARG LIBTAPI_TAG=1600.0.11.8
ARG CCTOOLS_TAG=1035.1.102-ld64-957.1

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      autoconf automake libtool make cmake ninja-build python3 pkg-config \
      git ca-certificates file \
      libssl-dev libxml2-dev uuid-dev zlib1g-dev libbz2-dev \
 && rm -rf /var/lib/apt/lists/*

ENV CC=clang CXX=clang++

RUN git clone -q --depth 1 --branch "${LIBTAPI_TAG}" \
      https://github.com/tpoechtrager/apple-libtapi.git /tmp/libtapi \
 && cd /tmp/libtapi \
 && INSTALLPREFIX=/opt/cctools ./build.sh \
 && ./install.sh \
 && rm -rf /tmp/libtapi

# cctools uses blocks and libdispatch, both from the Swift toolchain. ld64
# includes the blocks header as <block/Block.h>.
RUN mkdir -p /usr/local/include/block \
 && ln -s /usr/lib/swift/Block/Block.h /usr/local/include/block/Block.h

# cctools is built optimized, as configure's default flags would build it:
# setting CFLAGS and CXXFLAGS replaces them. Without optimization, this
# image's libstdc++ (GCC 15) checks vector indexes by default, and ld64
# aborts on one of those checks when it links Objective-C; the libc++ ld64
# is normally built against makes no such check. _GLIBCXX_NO_ASSERTIONS
# keeps them off whatever the optimization level.
RUN git clone -q --depth 1 --branch "${CCTOOLS_TAG}" \
      https://github.com/tpoechtrager/cctools-port.git /tmp/cctools \
 && cd /tmp/cctools/cctools \
 && ./configure --prefix=/opt/cctools --with-libtapi=/opt/cctools \
      CFLAGS="-O2 -I/usr/lib/swift" CXXFLAGS="-O2 -I/usr/lib/swift -D_GLIBCXX_NO_ASSERTIONS" \
      LDFLAGS="-L/usr/lib/swift/linux -Wl,-rpath,/usr/lib/swift/linux" \
 && make -j"$(nproc)" \
 && make install \
 && rm -rf /tmp/cctools

# The C libraries that some frameworks are over. Scripts/package-linux.py takes
# their headers and lists their symbols, to link to the copies Homebrew has on
# a Mac; nothing here runs them. FFmpeg's install names have its version, so it
# is the release Homebrew has, as in the workflow's swift-package-linux job,
# without the codecs, which add nothing to its interface.
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      curl xz-utils perl \
      libimobiledevice-dev libplist-dev libharfbuzz-dev libfreetype-dev libfontconfig-dev \
 && rm -rf /var/lib/apt/lists/*

ARG FFMPEG_VERSION=9.1
ARG FFMPEG_SHA256=1a4d394ae63d190a526cd052eb4415c156b5c5e2df37efab41a7de0b8fde2433
RUN mkdir /tmp/ffmpeg && cd /tmp/ffmpeg \
 && curl -fsSL -o ffmpeg.tar.xz "https://ffmpeg.org/releases/ffmpeg-${FFMPEG_VERSION}.tar.xz" \
 && echo "${FFMPEG_SHA256}  ffmpeg.tar.xz" | sha256sum -c - \
 && tar -xJf ffmpeg.tar.xz --strip-components 1 \
 && ./configure --prefix=/opt/ffmpeg --cc=clang --enable-shared --disable-static --disable-programs \
      --disable-doc --disable-autodetect --disable-everything --disable-x86asm \
 && make -j"$(nproc)" \
 && make install \
 && rm -rf /tmp/ffmpeg
ENV PKG_CONFIG_PATH=/opt/ffmpeg/lib/pkgconfig

# A checkout is mounted here with the owner it has outside, which git and
# SwiftPM would not read as another user.
RUN git config --system --add safe.directory '*'

# The tools stay off PATH: their ld would replace the host's linker.
# Scripts/darwin-toolchain.sh finds them through DARWIN_CCTOOLS.
ENV DARWIN_CCTOOLS=/opt/cctools \
    LD_LIBRARY_PATH=/opt/cctools/lib

# ld64 reports its version, which proves libtapi loads.
RUN /opt/cctools/bin/ld -v 2>&1 | grep -q ld64
