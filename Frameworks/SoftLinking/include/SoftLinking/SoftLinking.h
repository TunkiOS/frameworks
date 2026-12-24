// Written for this project: Apple publishes no header for this framework. The names are in the SDK's list of exports, and the
// types are those that calls with chosen lists agree with on macOS 27.0.
#ifdef __cplusplus
extern "C" {
#endif

/// Opens the first library that loads, of a list of paths that ends with NULL, and gives its handle as `dlopen` does; symbols are
/// looked up in that library only. If none loads it gives NULL, and `error`, if it isn't NULL, gets a new string with the
/// loader's message for every path, one a line, which the caller frees. `error` is left alone when a library loads.
__attribute__((visibility("default"))) extern void *_Nullable _sl_dlopen(const char *_Nullable const *_Nonnull paths, char *_Nullable *_Nullable error);
/// The same, without the messages.
__attribute__((visibility("default"))) extern void *_Nullable _sl_dlopen_audited(const char *_Nullable const *_Nonnull paths);

#ifdef __cplusplus
}
#endif
