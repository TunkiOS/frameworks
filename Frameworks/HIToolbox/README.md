# HIToolbox

HIToolbox is the public event and human-interface subframework of Carbon on
64-bit macOS. The current SDK's Carbon umbrella reexports HIToolbox alongside
ApplicationServices, CommonPanels, Help, ImageCapture, Ink, OpenScripting,
SecurityHI and SpeechRecognition.

The initial native module implements event creation, copying and retain
counts, typed parameter storage, numeric coercion, event timestamps, event
queues with posting priorities, duplicate rejection and removal, thread-local
event loops, waiting for events, handler registration and dispatch with
continuations, and secure-input nesting state. It also exposes the public Text Input Sources
functions and property keys for Graphite’s U.S. keyboard layout, including a
Unicode layout resource accepted by SDK UCKeyTranslate. The C
interfaces use the 64-bit SDK's OSType, ByteCount and ItemCount layouts.
GraphiteEvents supplies the event values, reference identity, queue ownership
and secure-input state. HIToolboxPrivate supplies the portable thread loop
and coercion integration.

The text input source uses a retained Core Foundation dictionary as its
internal reference, so its CF type ID matches the reference but is not a
distinct registered type. Additional installed layouts, input methods and
desktop selection changes remain pending.

The ABI fixture exercises reference lifetimes, copy identity and parameters
against public Carbon APIs on macOS. Desktop input delivery, the platform's
secure-input facility, CF object parameter ownership, complete AppleEvent
coercion, event-loop timers, hot-key registration,
HITheme and the remaining HIToolbox interfaces are still pending. The
Carbon umbrella and remaining subframeworks also require native modules.

The SwiftPM build needs a released Graphite version containing its
EventReference and EventReferenceQueue types and a versioned Cacao dependency.
