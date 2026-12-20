import _DarwinFoundation2._stdio
import _DarwinFoundation3._signal
import _DarwinFoundation3.unistd

// The C library's variadic functions in fixed forms, its streams and
// environment, and the macros the import of the headers can't give Swift:
// file modes, signal handlers and failure values.
//
// A variadic C function is reached here through a C function of the
// library's own (Variadic.c), which passes the extra argument as a variadic
// one: on arm64 that is on the stack, where a fixed one is in a register.

// MARK: Files

@_silgen_name("_darwin_overlay_open")
private func c_open(_ path: UnsafePointer<CChar>, _ oflag: Int32, _ mode: UInt32) -> Int32

@_silgen_name("_darwin_overlay_openat")
private func c_openat(_ fd: Int32, _ path: UnsafePointer<CChar>, _ oflag: Int32, _ mode: UInt32) -> Int32

@_silgen_name("_darwin_overlay_fcntl")
private func c_fcntl(_ fd: Int32, _ cmd: Int32, _ value: Int) -> Int32

@_silgen_name("_darwin_overlay_ioctl")
private func c_ioctl(_ fd: Int32, _ request: UInt, _ value: Int) -> Int32

/// Calls the C `open`, passing no creation mode.
public func open(_ path: UnsafePointer<CChar>, _ oflag: Int32) -> Int32 {
    c_open(path, oflag, 0)
}

/// Calls the C `open`, passing the given creation mode.
public func open(_ path: UnsafePointer<CChar>, _ oflag: Int32, _ mode: mode_t) -> Int32 {
    c_open(path, oflag, UInt32(mode))
}

/// Calls the C `openat`, passing no creation mode.
public func openat(_ fd: Int32, _ path: UnsafePointer<CChar>, _ oflag: Int32) -> Int32 {
    c_openat(fd, path, oflag, 0)
}

/// Calls the C `openat`, passing the given creation mode.
public func openat(_ fd: Int32, _ path: UnsafePointer<CChar>, _ oflag: Int32, _ mode: mode_t) -> Int32 {
    c_openat(fd, path, oflag, UInt32(mode))
}

/// Calls the C `fcntl` with no argument.
public func fcntl(_ fd: Int32, _ cmd: Int32) -> Int32 {
    c_fcntl(fd, cmd, 0)
}

/// Calls the C `fcntl` with an integer argument.
public func fcntl(_ fd: Int32, _ cmd: Int32, _ value: Int32) -> Int32 {
    c_fcntl(fd, cmd, Int(value))
}

/// Calls the C `fcntl` with a pointer argument.
public func fcntl(_ fd: Int32, _ cmd: Int32, _ ptr: UnsafeMutableRawPointer) -> Int32 {
    c_fcntl(fd, cmd, Int(bitPattern: ptr))
}

/// Calls the C `ioctl` with an integer argument.
public func ioctl(_ fd: CInt, _ request: UInt, _ value: CInt) -> CInt {
    c_ioctl(fd, request, Int(value))
}

/// Calls the C `ioctl` with a pointer argument.
public func ioctl(_ fd: CInt, _ request: UInt, _ ptr: UnsafeMutableRawPointer) -> CInt {
    c_ioctl(fd, request, Int(bitPattern: ptr))
}

/// Calls the C `ioctl` with no argument.
public func ioctl(_ fd: CInt, _ request: UInt) -> CInt {
    c_ioctl(fd, request, 0)
}

// MARK: Semaphores and mappings

/// A pointer to a C semaphore.
public typealias Semaphore = UnsafeMutablePointer<sem_t>

@_silgen_name("_darwin_overlay_sem_open")
private func c_sem_open(_ name: UnsafePointer<CChar>, _ oflag: Int32, _ mode: UInt32, _ value: UInt32) -> Semaphore?

/// SEM_FAILED, the address -1.
public var SEM_FAILED: Semaphore? {
    Semaphore(bitPattern: -1)
}

/// Opens a named semaphore that must already exist.
public func sem_open(_ name: UnsafePointer<CChar>, _ oflag: Int32) -> Semaphore? {
    c_sem_open(name, oflag, 0, 0)
}

/// Opens a named semaphore with a creation mode and initial value.
public func sem_open(_ name: UnsafePointer<CChar>, _ oflag: Int32, _ mode: mode_t, _ value: CUnsignedInt) -> Semaphore? {
    c_sem_open(name, oflag, UInt32(mode), value)
}

/// MAP_FAILED, the address -1.
public var MAP_FAILED: UnsafeMutableRawPointer! {
    UnsafeMutableRawPointer(bitPattern: -1)
}

// MARK: Streams and formatting

/// The C standard input stream.
public var stdin: UnsafeMutablePointer<FILE> {
    get { __stdinp }
    set { __stdinp = newValue }
}

/// The C standard output stream.
public var stdout: UnsafeMutablePointer<FILE> {
    get { __stdoutp }
    set { __stdoutp = newValue }
}

/// The C standard error stream.
public var stderr: UnsafeMutablePointer<FILE> {
    get { __stderrp }
    set { __stderrp = newValue }
}

/// Writes formatted output to the file descriptor, as the C `dprintf` does.
public func dprintf(_ fd: Int, _ format: UnsafePointer<Int8>, _ args: any CVarArg...) -> Int32 {
    withVaList(args) { vdprintf(Int32(fd), format, $0) }
}

/// Writes formatted output into a buffer of the given length, as the C `snprintf` does.
public func snprintf(ptr: UnsafeMutablePointer<Int8>, _ len: Int, _ format: UnsafePointer<Int8>, _ args: any CVarArg...) -> Int32 {
    withVaList(args) { vsnprintf(ptr, len, format, $0) }
}

// MARK: Processes

@_silgen_name("_NSGetEnviron")
private func environLocation() -> UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>>

/// The process's environment, which _NSGetEnviron() points to.
public var environ: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?> {
    environLocation().pointee
}

@_silgen_name("fork")
private func c_fork() -> Int32

@_silgen_name("vfork")
private func c_vfork() -> Int32

// Swift marks these unavailable in programs (a forked child can't run
// Swift code safely); they still do what they say.
/// Calls the C `fork`.
public func fork() -> Int32 {
    c_fork()
}

/// Calls the C `vfork`.
public func vfork() -> Int32 {
    c_vfork()
}

// MARK: Signals

/// The signal-handler value `SIG_DFL`.
public var SIG_DFL: sig_t? {
    nil
}

/// The signal-handler value `SIG_IGN`.
public var SIG_IGN: sig_t {
    unsafeBitCast(1 as Int, to: sig_t.self)
}

/// The signal-handler value `SIG_ERR`.
public var SIG_ERR: sig_t {
    unsafeBitCast(-1 as Int, to: sig_t.self)
}

/// The signal-handler value `SIG_HOLD`.
public var SIG_HOLD: sig_t {
    unsafeBitCast(5 as Int, to: sig_t.self)
}

// MARK: File modes

/// The file-mode constant `S_IFMT`.
public var S_IFMT: mode_t { 0o170000 }
/// The file-mode constant `S_IFIFO`.
public var S_IFIFO: mode_t { 0o010000 }
/// The file-mode constant `S_IFCHR`.
public var S_IFCHR: mode_t { 0o020000 }
/// The file-mode constant `S_IFDIR`.
public var S_IFDIR: mode_t { 0o040000 }
/// The file-mode constant `S_IFBLK`.
public var S_IFBLK: mode_t { 0o060000 }
/// The file-mode constant `S_IFREG`.
public var S_IFREG: mode_t { 0o100000 }
/// The file-mode constant `S_IFLNK`.
public var S_IFLNK: mode_t { 0o120000 }
/// The file-mode constant `S_IFSOCK`.
public var S_IFSOCK: mode_t { 0o140000 }
/// The file-mode constant `S_IFWHT`.
public var S_IFWHT: mode_t { 0o160000 }

/// The file-mode constant `S_IRWXU`.
public var S_IRWXU: mode_t { 0o700 }
/// The file-mode constant `S_IRUSR`.
public var S_IRUSR: mode_t { 0o400 }
/// The file-mode constant `S_IWUSR`.
public var S_IWUSR: mode_t { 0o200 }
/// The file-mode constant `S_IXUSR`.
public var S_IXUSR: mode_t { 0o100 }
/// The file-mode constant `S_IRWXG`.
public var S_IRWXG: mode_t { 0o070 }
/// The file-mode constant `S_IRGRP`.
public var S_IRGRP: mode_t { 0o040 }
/// The file-mode constant `S_IWGRP`.
public var S_IWGRP: mode_t { 0o020 }
/// The file-mode constant `S_IXGRP`.
public var S_IXGRP: mode_t { 0o010 }
/// The file-mode constant `S_IRWXO`.
public var S_IRWXO: mode_t { 0o007 }
/// The file-mode constant `S_IROTH`.
public var S_IROTH: mode_t { 0o004 }
/// The file-mode constant `S_IWOTH`.
public var S_IWOTH: mode_t { 0o002 }
/// The file-mode constant `S_IXOTH`.
public var S_IXOTH: mode_t { 0o001 }

/// The file-mode constant `S_ISUID`.
public var S_ISUID: mode_t { 0o4000 }
/// The file-mode constant `S_ISGID`.
public var S_ISGID: mode_t { 0o2000 }
/// The file-mode constant `S_ISVTX`.
public var S_ISVTX: mode_t { 0o1000 }
/// The file-mode constant `S_ISTXT`.
public var S_ISTXT: mode_t { S_ISVTX }
/// The file-mode constant `S_IREAD`.
public var S_IREAD: mode_t { S_IRUSR }
/// The file-mode constant `S_IWRITE`.
public var S_IWRITE: mode_t { S_IWUSR }
/// The file-mode constant `S_IEXEC`.
public var S_IEXEC: mode_t { S_IXUSR }

// MARK: Processes' start times

extension extern_proc {
    /// The start time, a member of the p_un union.
    @_transparent
    public var p_starttime: timeval {
        get { p_un.__p_starttime }
        set { p_un.__p_starttime = newValue }
    }
}
