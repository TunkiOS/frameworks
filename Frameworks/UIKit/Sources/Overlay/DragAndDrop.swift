// Drag and drop in Swift: loading the items of a session as Swift values
// that bridge to an Objective-C class the item providers can read.
import Foundation

@available(iOS 11.0, *)
extension UIDragDropSession {
  /// Whether an item's provider can make a value of the type, through the
  /// Objective-C class it bridges to.
  @available(iOS 11.0, *)
  @_Concurrency.MainActor @preconcurrency public func canLoadObjects<T>(ofClass: T.Type) -> Swift.Bool where T : Swift._ObjectiveCBridgeable, T._ObjectiveCType : Foundation.NSItemProviderReading {
    canLoadObjects(ofClass: T._ObjectiveCType.self as any Foundation.NSItemProviderReading.Type)
  }
}

@available(iOS 11.0, *)
extension UIDropSession {
  /// Loads a value of the type from each item that can make one, through
  /// the Objective-C class it bridges to, and calls the completion with them
  /// in the items' order. Returns the progress of the loading.
  @available(iOS 11.0, *)
  @_Concurrency.MainActor @preconcurrency public func loadObjects<T>(ofClass: T.Type, completion: @escaping ([T]) -> Swift.Void) -> Foundation.Progress where T : Swift._ObjectiveCBridgeable, T._ObjectiveCType : Foundation.NSItemProviderReading {
    loadObjects(ofClass: T._ObjectiveCType.self as any Foundation.NSItemProviderReading.Type) { objects in
      completion(objects.compactMap { ($0 as? T._ObjectiveCType).map(T._unconditionallyBridgeFromObjectiveC) })
    }
  }
}
