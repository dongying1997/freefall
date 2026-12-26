import Foundation

/// The interface copy lives in the app's `zh-Hans.lproj/Localizable.strings`.
///
/// SwiftUI localizes its own `LocalizedStringKey` literals. This helper is for
/// copy that reaches a view as a `String`: computed labels, notices, and
/// formatted sentences. With no localisation table (for example a test runner
/// or `swift run`), it returns the English source copy unchanged.
public enum L10n {
    public static func text(_ key: String) -> String {
        Bundle.main.localizedString(forKey: key, value: key, table: nil)
    }

    /// Localise a format string, then fill it with `arguments`.
    public static func format(_ key: String, _ arguments: CVarArg...) -> String {
        String(format: text(key), arguments: arguments)
    }
}

public extension String {
    /// Localised copy for a value that was assembled as a `String`.
    var localizedUI: String { L10n.text(self) }
}
