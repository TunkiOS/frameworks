// The answers of disk requests, with the numbers the public interface gives them.

/// How a request ended.
public enum Status: Int32, Sendable, CaseIterable {
    case success = 0
    case error = -119_930_879
    case busy, badArgument, exclusiveAccess, noResources, notFound, notMounted, notPermitted, notPrivileged, notReady, notWritable
    case unsupported
}

/// The keys of the dictionary a dissenter is.
public enum DissenterKey {
    public static let status = "DAStatus", statusString = "DAStatusString", processID = "DAProcessID"
}
