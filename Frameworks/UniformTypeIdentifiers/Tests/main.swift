import Foundation
import UniformTypeIdentifiers

// Run against Apple's framework as well: every expectation here holds there on macOS 27.

func type(_ identifier: String) -> UTType { UTType(identifier: identifier)! }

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
precondition(__UTTypeText.isDeclared && __UTTypeText.isPublicType && !__UTTypeText.isDynamic)

// Finding types.
precondition(UTType(identifier: "com.example.nope") == nil && UTType(filenameExtension: "") == nil && UTType(mimeType: "garbage") == nil)
precondition(UTType(filenameExtension: "PNG") === __UTTypePNG && UTType(mimeType: "image/png") === __UTTypePNG)
let made = UTType(filenameExtension: "zzqq")!
precondition(made.identifier == "dyn.ah62d4rv4ge81y8xvse" && made.isDynamic && !made.isDeclared)
precondition(made.tags == ["public.filename-extension": ["zzqq"]])
precondition(UTType(filenameExtension: "app", conformingTo: __UTTypeDirectory) === __UTTypeApplicationBundle)
precondition(UTType(tag: "mp4", tagClass: __UTTagClassFilenameExtension, conformingTo: nil) === __UTTypeMPEG4Movie)
precondition(UTType.types(withTag: "mp4", tagClass: __UTTagClassFilenameExtension, conformingTo: nil).prefix(2) == [__UTTypeMPEG4Movie, __UTTypeMPEG4Audio])
precondition(UTType.exportedType(withIdentifier: "com.example.nope", conformingTo: __UTTypeImage).supertypes.isEmpty)
precondition(UTType.importedType(withIdentifier: "public.text") === __UTTypeText)

// Conformance and equality.
precondition(__UTTypePNG.conforms(to: __UTTypeImage) && __UTTypePNG.conforms(to: __UTTypePNG))
precondition(__UTTypePNG.isSubtype(of: __UTTypeImage) && !__UTTypePNG.isSubtype(of: __UTTypePNG))
precondition(__UTTypeImage.isSupertype(of: __UTTypePNG))
precondition(Set(__UTTypePNG.supertypes.map(\.identifier)) == ["public.image", "public.data", "public.content", "public.item"])
precondition(made == UTType(filenameExtension: "ZZQQ") && made.hash == UTType(filenameExtension: "ZZQQ")!.hash && made != __UTTypePNG)
precondition(made.description == made.identifier && made.debugDescription.hasSuffix("(dynamic, not declared)"))
precondition(__UTTypeText.copy() as AnyObject === __UTTypeText)

// Archives. The system's class of the same name is loaded in this process too, so the class is named.
for original in [__UTTypeText!, made] {
    let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
    let reader = try NSKeyedUnarchiver(forReadingFrom: data)
    reader.setClass(UTType.self, forClassName: "UTType")
    precondition(reader.decodeObject(of: UTType.self, forKey: NSKeyedArchiveRootObjectKey) == original)
}

// Names and URLs. The system calls these methods with its own types, so the system's are put back afterwards.
precondition(useCategories(of: NSString.self) == 2 && useCategories(of: NSURL.self) == 2)
precondition(("/x/y" as NSString).appendingPathComponent("a", conformingTo: __UTTypePlainText) == "/x/y/a.txt")
precondition(("a.htm" as NSString).appendingPathExtension(for: __UTTypeHTML) == "a.htm")
precondition(("a.png" as NSString).appendingPathExtension(for: __UTTypePlainText) == "a.png.txt")
let folder = NSURL(fileURLWithPath: "/x/y", isDirectory: true)
precondition(folder.appendingPathComponent("a", conformingTo: __UTTypeJPEG).absoluteString == "file:///x/y/a.jpeg")
precondition(folder.appendingPathComponent("a", conformingTo: __UTTypeFolder).absoluteString == "file:///x/y/a/")
precondition(NSURL(string: "http://e.com/a?q=1#f")!.appendingPathExtension(for: __UTTypePNG).absoluteString == "http://e.com/a.png?q=1#f")
precondition(NSURL(string: "http://e.com/a/")!.appendingPathExtension(for: __UTTypePNG).absoluteString == "http://e.com/a.png")
_ = useCategories(of: NSString.self, tested: false)
_ = useCategories(of: NSURL.self, tested: false)

// Item providers. Types are compared by name: Swift finds the class for a generic cast by its name, which
// here can be the system's.
func names(_ types: [AnyObject]) -> [String] { types.map { $0.value(forKey: "identifier") as! String } }
let provider = NSItemProvider()
provider.__registerDataRepresentation(forContentType: __UTTypePNG, visibility: .all) { $0(Data([1, 2]), nil); return nil }
provider.__registerFileRepresentation(forContentType: __UTTypePlainText, visibility: .all, openInPlace: true) { $0(nil, false, nil); return nil }
precondition(names(provider.registeredContentTypes) == [__UTTypePNG.identifier, __UTTypePlainText.identifier])
precondition(names(provider.registeredContentTypesForOpenInPlace) == [__UTTypePlainText.identifier])
precondition(names(provider.registeredContentTypes(conformingTo: __UTTypeImage)) == [__UTTypePNG.identifier])
let loaded = DispatchSemaphore(value: 0)
_ = provider.__loadDataRepresentation(forContentType: __UTTypePNG) { data, error in
    precondition(data == Data([1, 2]) && error == nil)
    loaded.signal()
}
precondition(loaded.wait(timeout: .now() + 10) == .success)

let file = FileManager.default.temporaryDirectory.appendingPathComponent("uti-\(getpid()).txt")
try Data("contents".utf8).write(to: file)
let files = NSItemProvider(__contentsOf: file, contentType: nil, openInPlace: true, coordinated: false, visibility: .all)
precondition(names(files.registeredContentTypes) == [__UTTypePlainText.identifier] && names(files.registeredContentTypesForOpenInPlace) == [__UTTypePlainText.identifier])
_ = files.__loadFileRepresentation(forContentType: __UTTypePlainText, openInPlace: false) { url, inPlace, error in
    precondition(error == nil && !inPlace && url.flatMap { try? Data(contentsOf: $0) } == Data("contents".utf8))
    loaded.signal()
}
precondition(loaded.wait(timeout: .now() + 10) == .success)
try FileManager.default.removeItem(at: file)
print("UniformTypeIdentifiers: passed")
