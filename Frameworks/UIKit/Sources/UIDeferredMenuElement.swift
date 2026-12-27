import Foundation

/// A deferred element's block, cache and identifier, in an object of their own.
final class DeferredElementRecord {
    var provider: ((@escaping ([UIMenuElement]) -> Void) -> Void)?
    var cached: [UIMenuElement]?
    var caches = true
    var identifier = ""
    var usesFocus = false
    var waiting: [([UIMenuElement]) -> Void] = []
}

@objc @implementation
extension UIDeferredMenuElement {
    @nonobjc final let deferredRecord = DeferredElementRecord()

    /// Gives the element its block, caching and identifier, and the title
    /// every deferred element shows while it loads.
    ///
    /// QUIRK: the title is "Loading…"; observed on Mac Catalyst 27.0, pinned
    /// by `testDeferredMenuElement`.
    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc(_compatConfigureWithProvider:caches:identifier:usesFocus:)
    func _compatConfigure(provider: ((@escaping ([UIMenuElement]) -> Void) -> Void)?, caches: Bool,
                          identifier: UIDeferredMenuElement.Identifier, usesFocus: Bool) {
        elementRecord.title = "Loading…"
        deferredRecord.provider = provider
        deferredRecord.caches = caches
        deferredRecord.identifier = identifier.rawValue
        deferredRecord.usesFocus = usesFocus
    }

    @available(iOS 26.0, macCatalyst 26.0, *)
    /// The element's name.
    @objc var identifier: UIDeferredMenuElement.Identifier { UIDeferredMenuElement.Identifier(rawValue: deferredRecord.identifier) }

    /// The same element: a deferred element is copied by reference.
    ///
    /// QUIRK: `copy` answers the element itself, as observed on Mac Catalyst
    /// 27.0, pinned by `testDeferredMenuElement`.
    @objc(copyWithZone:) public override func copy(with zone: NSZone?) -> Any { self }

    /// Hands the elements to the block, from the cache when there is one; a
    /// cached element runs its provider once however many ask meanwhile.
    @objc(_compatLoadElements:) func _compatLoadElements(_ completion: @escaping ([UIMenuElement]) -> Void) {
        let record = deferredRecord
        if let cached = record.cached { completion(cached); return }
        var provider = record.provider
        if record.usesFocus {
            if #available(iOS 26.0, macCatalyst 26.0, *) { provider = focusedProvider() } else { provider = nil }
        }
        guard let provider else { completion([]); return }
        if record.caches {
            record.waiting.append(completion)
            guard record.waiting.count == 1 else { return }
            provider { elements in
                record.cached = elements
                let waiting = record.waiting
                record.waiting = []
                for block in waiting { block(elements) }
            }
        } else {
            provider(completion)
        }
    }

    /// Whether the elements were given and kept.
    @objc var _compatHasCachedElements: Bool { deferredRecord.cached != nil }
}

@available(iOS 26.0, macCatalyst 26.0, *)
extension UIDeferredMenuElement {
    /// The block of the first responder, from the key window's first
    /// responder up the chain, that gives a provider for this element.
    @nonobjc func focusedProvider() -> ((@escaping ([UIMenuElement]) -> Void) -> Void)? {
        var responder: UIResponder? = UIApplication.shared.keyWindow?.windowRecord.firstResponder
            ?? UIApplication.shared.keyWindow
        while let current = responder {
            if let found = current.provider(for: self) { return found.block }
            responder = current.next
        }
        return UIApplication.shared.provider(for: self)?.block
    }
}

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension UIDeferredMenuElement.Provider {
    @nonobjc final let block: ((@escaping ([UIMenuElement]) -> Void) -> Void)?

    /// Makes a provider over a block.
    @objc(initForCompatBlock:) init(_compatBlock elementProvider: @escaping (@escaping ([UIMenuElement]) -> Void) -> Void) {
        block = elementProvider
        super.init()
    }

    /// Makes a provider that gives no elements.
    @objc override init() {
        block = nil
        super.init()
    }
}

@objc(UIDeferredMenuElement) @implementation
extension UIResponder {
    /// A plain responder gives no provider.
    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc(providerForDeferredMenuElement:) func provider(for deferredElement: UIDeferredMenuElement) -> UIDeferredMenuElement.Provider? { nil }
}
