import Foundation

extension ExportSettings {
    /// Short recipe description, e.g. "WebP 80 · Fit 1600 px wide".
    public var summary: String {
        [formatSummary, resize.summary].joined(separator: " · ")
    }

    public var formatSummary: String {
        if format == .webp && webpLossless { return String(localized: "WebP lossless", bundle: .module) }
        return format.usesQuality(webpLossless: webpLossless) ? "\(format.displayName) \(effectiveQuality)" : format.displayName
    }
}

extension ResizeSettings {
    public var summary: String {
        switch mode {
        case .original:
            return String(localized: "Original size", bundle: .module)
        case .fit:
            switch (maxWidth, maxHeight) {
            case let (w?, h?): return String(localized: "Fit \(String(w))×\(String(h))", bundle: .module)
            case let (w?, nil): return String(localized: "Fit \(String(w)) px wide", bundle: .module)
            case let (nil, h?): return String(localized: "Fit \(String(h)) px tall", bundle: .module)
            case (nil, nil): return String(localized: "Original size", bundle: .module)
            }
        case .exact:
            return "\(exactWidth)×\(exactHeight) \(preserveAspectRatio ? String(localized: "crop", bundle: .module) : String(localized: "stretch", bundle: .module))"
        case .widths:
            let list = normalizedWidths.map(String.init).joined(separator: "/")
            return list.isEmpty ? String(localized: "No widths", bundle: .module) : String(localized: "\(list) px", bundle: .module)
        }
    }
}
