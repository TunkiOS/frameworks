// Apple's CoreText has UTType in its Swift interface, so importing it also checks that ours can take the place of
// Apple's under it.
import CoreText
import Foundation
import UniformTypeIdentifiers

// Run against Apple's framework as well: every expectation here holds there on macOS 27.

func type(_ identifier: String) -> UTTypeReference { UTTypeReference(identifier)! }

/// The structure that a class's object is bridged to, which Swift's declarations take in its place.
func value(_ type: UTTypeReference) -> UTType { type as UTType }

// Collections of types are read as Objective-C has them: to bridge their elements, Swift finds the class by its name,
// which here can be the system's.

/// The identifiers of the types in a collection that a method of Objective-C returned.
func identifiers(_ types: Any?) -> [String] { (types as! NSArray).value(forKey: "identifier") as! [String] }

/// What `typesWithTag:tagClass:conformingToType:` returns, for any type.
func types(tag: String, tagClass: String) -> NSArray {
    let selector = #selector(UTTypeReference.types(tag:tagClass:conformingTo:))
    typealias Function = @convention(c) (AnyClass, Selector, NSString, NSString, AnyObject?) -> NSArray
    let function = unsafeBitCast(method_getImplementation(class_getClassMethod(UTTypeReference.self, selector)!), to: Function.self)
    return function(UTTypeReference.self, selector, tag as NSString, tagClass as NSString, nil)
}

/// Makes a class use the category methods of the library under test, or the system's. Foundation loads the system's
/// framework too, and a class with two categories that define a method uses either.
func useCategories(of type: AnyClass, tested: Bool = true) -> Int {
    func image(_ method: Method) -> String? {
        var info = Dl_info()
        let address = unsafeBitCast(method_getImplementation(method), to: UnsafeRawPointer.self)
        return dladdr(address, &info) == 0 ? nil : String(cString: info.dli_fname)
    }
    let library = class_getImageName(object_getClass(__UTTypeText)).map { String(cString: $0) }
    var count: UInt32 = 0
    guard let list = class_copyMethodList(type, &count) else { return 0 }
    defer { free(list) }
    let system = "/System/Library/Frameworks/UniformTypeIdentifiers.framework/Versions/A/UniformTypeIdentifiers"
    let ours = (0..<Int(count)).map { list[$0] }.filter { image($0) == (tested ? library : system) }
    for method in ours {
        guard let used = class_getInstanceMethod(type, method_getName(method)), used != method else { continue }
        method_exchangeImplementations(used, method)
    }
    return ours.count
}
precondition(useCategories(of: NSItemProvider.self) == 8)

// Constants are set when the library loads, and are the objects lookups find.
precondition(__UTTypeText === type("public.text") && __UTTypePNG.identifier == "public.png")
precondition(__UTTypePNG.preferredFilenameExtension == "png" && __UTTypePNG.preferredMIMEType == "image/png")
precondition(__UTTypeVCard.referenceURL == URL(string: "https://tools.ietf.org/html/rfc6350") && __UTTypePNG.version == nil)
precondition(__UTTypePlainText.localizedDescription == "text")
precondition(__UTTypeText.isDeclared && __UTTypeText.isPublic && !__UTTypeText.isDynamic)

// Finding types.
precondition(UTTypeReference("com.example.nope") == nil && UTTypeReference(filenameExtension: "") == nil && UTTypeReference(mimeType: "garbage") == nil)
precondition(UTTypeReference(filenameExtension: "PNG") === __UTTypePNG && UTTypeReference(mimeType: "image/png") === __UTTypePNG)
let made = UTTypeReference(filenameExtension: "zzqq")!
precondition(made.identifier == "dyn.ah62d4rv4ge81y8xvse" && made.isDynamic && !made.isDeclared)
precondition(made.tags == ["public.filename-extension": ["zzqq"]])
precondition(UTTypeReference(filenameExtension: "app", conformingTo: value(__UTTypeDirectory)) === __UTTypeApplicationBundle)
precondition(UTTypeReference(tag: "mp4", tagClass: __UTTagClassFilenameExtension, conformingTo: nil) === __UTTypeMPEG4Movie)
let movies = types(tag: "mp4", tagClass: __UTTagClassFilenameExtension)
precondition(movies[0] as AnyObject === __UTTypeMPEG4Movie && movies[1] as AnyObject === __UTTypeMPEG4Audio)
let exported = UTTypeReference(exportedAs: "com.example.nope", conformingTo: value(__UTTypeImage))
precondition((exported.value(forKey: "supertypes") as! NSSet).count == 0)
precondition(UTTypeReference(importedAs: "public.text") === __UTTypeText)
precondition(UTTypeReference(exportedAs: "com.example.nope").identifier == "com.example.nope")
precondition(UTTypeReference(importedAs: "com.example.nope", conformingTo: value(__UTTypeImage)).identifier == "com.example.nope")
if #available(macOS 27.0, macCatalyst 27.0, *) {
    precondition(UTTypeReference(identifier: "com.example.nope", allowUndeclared: false) == nil)
    precondition(UTTypeReference(identifier: "com.example.nope", allowUndeclared: true)?.isDeclared == false)
}

// Types can be passed between threads.
func passed<Value: Sendable>(_ value: Value) -> Value { value }
precondition(passed(__UTTypeText!) === __UTTypeText)

// Conformance and equality.
precondition(__UTTypePNG.conforms(to: value(__UTTypeImage)) && __UTTypePNG.conforms(to: value(__UTTypePNG)))
precondition(__UTTypePNG.isSubtype(of: value(__UTTypeImage)) && !__UTTypePNG.isSubtype(of: value(__UTTypePNG)))
precondition(__UTTypeImage.isSupertype(of: value(__UTTypePNG)))
precondition(__UTTypePNG.value(forKeyPath: "supertypes.identifier") as! Set<String> == ["public.image", "public.data", "public.content", "public.item"])
precondition(made == UTTypeReference(filenameExtension: "ZZQQ") && made.hash == UTTypeReference(filenameExtension: "ZZQQ")!.hash && made != __UTTypePNG)
precondition(made.description == made.identifier && made.debugDescription.hasSuffix("(dynamic, not declared)"))
precondition(__UTTypeText.copy() as AnyObject === __UTTypeText)

// Archives. The system's class of the same name is loaded in this process too, so the class is named.
for original in [__UTTypeText!, made] {
    let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
    let reader = try NSKeyedUnarchiver(forReadingFrom: data)
    reader.setClass(UTTypeReference.self, forClassName: "UTType")
    precondition(reader.decodeObject(of: UTTypeReference.self, forKey: NSKeyedArchiveRootObjectKey) == original)
}

// Names and URLs. The system calls these methods with its own types, so the system's are put back afterwards.
precondition(useCategories(of: NSString.self) == 2 && useCategories(of: NSURL.self) == 2)
precondition(("/x/y" as NSString).appendingPathComponent("a", conformingTo: value(__UTTypePlainText)) == "/x/y/a.txt")
precondition(("a.htm" as NSString).appendingPathExtension(for: value(__UTTypeHTML)) == "a.htm")
precondition(("a.png" as NSString).appendingPathExtension(for: value(__UTTypePlainText)) == "a.png.txt")
let folder = NSURL(fileURLWithPath: "/x/y", isDirectory: true)
precondition(folder.appendingPathComponent("a", conformingTo: value(__UTTypeJPEG)).absoluteString == "file:///x/y/a.jpeg")
precondition(folder.appendingPathComponent("a", conformingTo: value(__UTTypeFolder)).absoluteString == "file:///x/y/a/")
precondition(NSURL(string: "http://e.com/a?q=1#f")!.appendingPathExtension(for: value(__UTTypePNG)).absoluteString == "http://e.com/a.png?q=1#f")
precondition(NSURL(string: "http://e.com/a/")!.appendingPathExtension(for: value(__UTTypePNG)).absoluteString == "http://e.com/a.png")
_ = useCategories(of: NSString.self, tested: false)
_ = useCategories(of: NSURL.self, tested: false)

// Item providers.
let provider = NSItemProvider()
provider.__registerDataRepresentation(forContentType: value(__UTTypePNG), visibility: .all) { $0(Data([1, 2]), nil); return nil }
provider.__registerFileRepresentation(forContentType: value(__UTTypePlainText), visibility: .all, openInPlace: true) { $0(nil, false, nil); return nil }
precondition(identifiers(provider.value(forKey: "registeredContentTypes")) == [__UTTypePNG.identifier, __UTTypePlainText.identifier])
precondition(identifiers(provider.value(forKey: "registeredContentTypesForOpenInPlace")) == [__UTTypePlainText.identifier])
precondition(identifiers(provider.perform(#selector(NSItemProvider.registeredContentTypes(conformingTo:)), with: __UTTypeImage).takeUnretainedValue()) == [__UTTypePNG.identifier])
let loaded = DispatchSemaphore(value: 0)
_ = provider.__loadDataRepresentation(forContentType: value(__UTTypePNG)) { data, error in
    precondition(data == Data([1, 2]) && error == nil)
    loaded.signal()
}
precondition(loaded.wait(timeout: .now() + 10) == .success)

let file = FileManager.default.temporaryDirectory.appendingPathComponent("uti-\(getpid()).txt")
try Data("contents".utf8).write(to: file)
let files = NSItemProvider(__contentsOf: file, contentType: nil, openInPlace: true, coordinated: false, visibility: .all)
precondition(identifiers(files.value(forKey: "registeredContentTypes")) == [__UTTypePlainText.identifier] && identifiers(files.value(forKey: "registeredContentTypesForOpenInPlace")) == [__UTTypePlainText.identifier])
_ = files.__loadFileRepresentation(forContentType: value(__UTTypePlainText), openInPlace: false) { url, inPlace, error in
    precondition(error == nil && !inPlace && url.flatMap { try? Data(contentsOf: $0) } == Data("contents".utf8))
    loaded.signal()
}
precondition(loaded.wait(timeout: .now() + 10) == .success)
try FileManager.default.removeItem(at: file)
print("UniformTypeIdentifiers: passed")
