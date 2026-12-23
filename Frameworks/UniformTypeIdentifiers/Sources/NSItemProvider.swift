import Foundation

@objc(UTType) @implementation
extension NSItemProvider {
    /// A provider of a file's contents. Without a type, the file's extension says it.
    @objc(initWithContentsOfURL:contentType:openInPlace:coordinated:visibility:)
    convenience init(__contentsOf fileURL: URL, contentType: UTTypeReference?, openInPlace: Bool, coordinated: Bool,
                     visibility: NSItemProviderRepresentationVisibility) {
        self.init()
        let type = contentType ?? UTTypeReference(filenameExtension: fileURL.pathExtension) ?? UTTypeReference(identifier: "public.data")!
        suggestedName = fileURL.lastPathComponent
        __registerFileRepresentation(forContentType: type, visibility: visibility, openInPlace: openInPlace) { completion in
            completion(fileURL, coordinated, nil)
            return nil
        }
    }

    @objc(registerDataRepresentationForContentType:visibility:loadHandler:)
    func __registerDataRepresentation(forContentType contentType: UTTypeReference, visibility: NSItemProviderRepresentationVisibility,
                                      loadHandler: @escaping (@escaping (Data?, Error?) -> Void) -> Progress?) {
        registerDataRepresentation(forTypeIdentifier: contentType.identifier, visibility: visibility, loadHandler: loadHandler)
    }

    @objc(registerFileRepresentationForContentType:visibility:openInPlace:loadHandler:)
    func __registerFileRepresentation(forContentType contentType: UTTypeReference, visibility: NSItemProviderRepresentationVisibility, openInPlace: Bool,
                                      loadHandler: @escaping (@escaping (URL?, Bool, Error?) -> Void) -> Progress?) {
        registerFileRepresentation(forTypeIdentifier: contentType.identifier, fileOptions: openInPlace ? .openInPlace : [],
                                   visibility: visibility, loadHandler: loadHandler)
    }

    /// The types of the registered representations, in the order they were registered.
    var registeredContentTypes: [UTTypeReference] { registeredTypeIdentifiers.compactMap { UTTypeReference(identifier: $0) } }

    var registeredContentTypesForOpenInPlace: [UTTypeReference] {
        registeredTypeIdentifiers(fileOptions: .openInPlace).compactMap { UTTypeReference(identifier: $0) }
    }

    @objc(registeredContentTypesConformingToContentType:)
    func registeredContentTypes(conformingTo contentType: UTTypeReference) -> [UTTypeReference] {
        registeredContentTypes.filter { $0.conforms(to: contentType) }
    }

    @objc(loadDataRepresentationForContentType:completionHandler:)
    func __loadDataRepresentation(forContentType contentType: UTTypeReference, completionHandler: @escaping (Data?, Error?) -> Void) -> Progress {
        loadDataRepresentation(forTypeIdentifier: contentType.identifier, completionHandler: completionHandler)
    }

    /// Loads a file, in place when that is asked for and the provider allows it, and otherwise a copy of it.
    @objc(loadFileRepresentationForContentType:openInPlace:completionHandler:)
    func __loadFileRepresentation(forContentType contentType: UTTypeReference, openInPlace: Bool,
                                  completionHandler: @escaping (URL?, Bool, Error?) -> Void) -> Progress {
        guard openInPlace else {
            return loadFileRepresentation(forTypeIdentifier: contentType.identifier) { completionHandler($0, false, $1) }
        }
        return loadInPlaceFileRepresentation(forTypeIdentifier: contentType.identifier, completionHandler: completionHandler)
    }
}
