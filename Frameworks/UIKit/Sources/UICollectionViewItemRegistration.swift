import UIKitPrivate
import Foundation

@objc @implementation
extension __UICollectionViewCellRegistration {
    @nonobjc final var registeredClass: AnyClass?
    @nonobjc final var registeredNib: UINib?
    @nonobjc final var handler: __UICollectionViewCellRegistrationConfigurationHandler = { _, _, _ in }
    /// The reuse identifier the registration is registered under: one of its own.
    @nonobjc final let identifier = UUID().uuidString
    /// The collection views it is registered with.
    @nonobjc final let registeredIn = NSHashTable<UICollectionView>.weakObjects()

    /// The cell class, or nil for a nib.
    @objc var cellClass: AnyClass? { registeredClass }

    /// The nib, or nil for a class.
    @objc var cellNib: UINib? { registeredNib }

    /// The block that configures each cell.
    @objc var configurationHandler: __UICollectionViewCellRegistrationConfigurationHandler { handler }

    /// Fills in a registration made by the class factories.
    @objc(_compatSetCellClass:nib:handler:) func _compatSet(cellClass: AnyClass?, nib: UINib?,
                                                          handler: @escaping __UICollectionViewCellRegistrationConfigurationHandler) {
        registeredClass = cellClass
        registeredNib = nib
        self.handler = handler
    }
}

@objc @implementation
extension __UICollectionViewSupplementaryRegistration {
    @nonobjc final var registeredClass: AnyClass?
    @nonobjc final var registeredNib: UINib?
    @nonobjc final var kind = ""
    @nonobjc final var handler: __UICollectionViewSupplementaryRegistrationConfigurationHandler = { _, _, _ in }
    /// The reuse identifier the registration is registered under: one of its own.
    @nonobjc final let identifier = UUID().uuidString
    /// The collection views it is registered with.
    @nonobjc final let registeredIn = NSHashTable<UICollectionView>.weakObjects()

    /// The view class, or nil for a nib.
    @objc var supplementaryClass: AnyClass? { registeredClass }

    /// The nib, or nil for a class.
    @objc var supplementaryNib: UINib? { registeredNib }

    /// The kind of supplementary view.
    @objc var elementKind: String { kind }

    /// The block that configures each view.
    @objc var configurationHandler: __UICollectionViewSupplementaryRegistrationConfigurationHandler { handler }

    /// Fills in a registration made by the class factories.
    @objc(_compatSetSupplementaryClass:nib:elementKind:handler:)
    func _compatSet(supplementaryClass: AnyClass?, nib: UINib?, elementKind: String,
                    handler: @escaping __UICollectionViewSupplementaryRegistrationConfigurationHandler) {
        registeredClass = supplementaryClass
        registeredNib = nib
        kind = elementKind
        self.handler = handler
    }
}

@objc(UICollectionViewItemRegistration) @implementation
extension UICollectionView {
    /// A cell of the registration, configured for an item. The registration's class or nib is
    /// registered under an identifier of its own the first time it is used with this view.
    @objc(dequeueConfiguredReusableCellWithRegistration:forIndexPath:item:)
    func dequeueConfiguredReusableCell(with registration: __UICollectionViewCellRegistration, for indexPath: IndexPath,
                                       item: Any) -> UICollectionViewCell {
        if !registration.registeredIn.contains(self) {
            if let nib = registration.registeredNib {
                register(nib, forCellWithReuseIdentifier: registration.identifier)
            } else {
                register(registration.registeredClass, forCellWithReuseIdentifier: registration.identifier)
            }
            registration.registeredIn.add(self)
        }
        let cell = dequeueReusableCell(withReuseIdentifier: registration.identifier, for: indexPath)
        registration.handler(cell, indexPath, item)
        return cell
    }

    /// A supplementary view of the registration, configured. The registration's class or nib is
    /// registered for its kind under an identifier of its own the first time it is used with this view.
    @objc(dequeueConfiguredReusableSupplementaryViewWithRegistration:forIndexPath:)
    func dequeueConfiguredReusableSupplementaryView(with registration: __UICollectionViewSupplementaryRegistration,
                                                for indexPath: IndexPath) -> UICollectionReusableView {
        if !registration.registeredIn.contains(self) {
            if let nib = registration.registeredNib {
                register(nib, forSupplementaryViewOfKind: registration.kind, withReuseIdentifier: registration.identifier)
            } else {
                register(registration.registeredClass, forSupplementaryViewOfKind: registration.kind,
                         withReuseIdentifier: registration.identifier)
            }
            registration.registeredIn.add(self)
        }
        let view = dequeueReusableSupplementaryView(ofKind: registration.kind, withReuseIdentifier: registration.identifier, for: indexPath)
        registration.handler(view, registration.kind, indexPath)
        return view
    }
}
