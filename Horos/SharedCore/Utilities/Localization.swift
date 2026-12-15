import Foundation

/// Looks a fixed English phrase up in Localizable.xcstrings.
///
/// Reusable components (section headers, stat tiles, badges…) take plain
/// `String`s so that already-localized dynamic text can be passed to them
/// too. Literal phrases are translated here; anything not in the catalog
/// (names, numbers, text that is already translated) passes through as-is.
func loc(_ text: String) -> String {
    NSLocalizedString(text, comment: "")
}
