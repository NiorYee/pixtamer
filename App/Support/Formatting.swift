import Foundation
import PixtamerKit

enum Formatting {
    static func bytes(_ count: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: count, countStyle: .file)
    }

    /// "68% smaller" / "12% larger" / "Same size". Nil fraction → nil.
    static func savings(_ fraction: Double?) -> String? {
        guard let fraction else { return nil }
        let percent = Int((abs(fraction) * 100).rounded())
        if percent == 0 { return String(localized: "Same size") }
        return fraction > 0 ? String(localized: "\(String(percent))% smaller") : String(localized: "\(String(percent))% larger")
    }

    /// Compact signed form for table cells: "−68%" / "+12%".
    static func signedPercent(_ fraction: Double) -> String {
        let percent = Int((fraction * 100).rounded())
        if percent == 0 { return "±0%" }
        return percent > 0 ? "−\(percent)%" : "+\(-percent)%"
    }

    static func fraction(original: Int64, output: Int64) -> Double? {
        guard original > 0 else { return nil }
        return Double(original - output) / Double(original)
    }

    static func duration(_ seconds: TimeInterval) -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = seconds >= 60 ? [.minute, .second] : [.second]
        formatter.unitsStyle = .abbreviated
        return formatter.string(from: max(seconds, seconds < 1 ? 0 : 1)) ?? "\(Int(seconds))s"
    }

    // Counted nouns. Plural forms live in Localizable.xcstrings.
    static func images(_ n: Int) -> String { String(localized: "\(n) images") }
    static func exportedImages(_ n: Int) -> String { String(localized: "\(n) exported images") }
    static func files(_ n: Int) -> String { String(localized: "\(n) files") }
    static func existingFiles(_ n: Int) -> String { String(localized: "\(n) existing files") }
    static func nonImageFiles(_ n: Int) -> String { String(localized: "\(n) non-image files") }
    static func outputs(_ n: Int) -> String { String(localized: "\(n) outputs") }
    static func sizes(_ n: Int) -> String { String(localized: "\(n) sizes") }
}
