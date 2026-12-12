import Foundation

public struct ValidationIssue: Hashable, Sendable, Identifiable {
    public enum Severity: Hashable, Sendable { case error, warning }
    public enum Field: Hashable, Sendable { case format, quality, resize, widths, naming, subfolder, metadata }

    public var id: String { "\(field)-\(message)" }
    public let field: Field
    public let severity: Severity
    public let message: String

    public init(_ field: Field, _ severity: Severity, _ message: String) {
        self.field = field
        self.severity = severity
        self.message = message
    }
}

extension ExportSettings {
    /// Checks the recipe before export. Errors block export; warnings are shown inline only.
    public func validate(availableFormats: [OutputFormat]) -> [ValidationIssue] {
        var issues: [ValidationIssue] = []

        if !availableFormats.contains(format) {
            issues.append(.init(.format, .error, String(localized: "\(format.displayName) export isn’t available on this Mac. Choose another format.", bundle: .module)))
        }

        if format.usesQuality(webpLossless: webpLossless) && !Self.qualityRange.contains(quality) {
            issues.append(.init(.quality, .error, String(localized: "Quality must be between 1 and 100.", bundle: .module)))
        }

        issues += resize.validate(format: format)

        if naming.mode == .template {
            for message in FilenameRenderer.templateErrors(naming.template, multipleWidths: resize.mode == .widths) {
                issues.append(.init(.naming, .error, message))
            }
            for message in FilenameRenderer.templateWarnings(naming.template) {
                issues.append(.init(.naming, .warning, message))
            }
        }
        if naming.mode == .suffix {
            if naming.suffix.contains("/") || naming.suffix.contains(":") {
                issues.append(.init(.naming, .error, String(localized: "Suffix can’t contain / or :.", bundle: .module)))
            } else if naming.suffix.trimmingCharacters(in: .whitespaces).isEmpty {
                issues.append(.init(.naming, .warning, String(localized: "Suffix is empty, so names match the originals.", bundle: .module)))
            }
        }

        for message in SubfolderResolver.errors(rule: subfolder) {
            issues.append(.init(.subfolder, .error, message))
        }

        if metadata != .strip && !format.supportsMetadata {
            issues.append(.init(.metadata, .warning, String(localized: "\(format.displayName) export removes metadata in this version.", bundle: .module)))
        }
        return issues
    }
}

extension ResizeSettings {
    func validate(format: OutputFormat) -> [ValidationIssue] {
        var issues: [ValidationIssue] = []
        let limit = min(Self.maxRequestedDimension, format.maxDimension)
        func check(_ value: Int?, _ label: String, field: ValidationIssue.Field = .resize) {
            guard let value else { return }
            if value < 1 {
                issues.append(.init(field, .error, String(localized: "\(label) must be at least 1 px.", bundle: .module)))
            } else if value > limit {
                issues.append(.init(field, .error, String(localized: "\(label) can’t exceed \(String(limit)) px for \(format.displayName).", bundle: .module)))
            }
        }

        switch mode {
        case .original:
            break
        case .fit:
            check(maxWidth, String(localized: "Maximum width", bundle: .module))
            check(maxHeight, String(localized: "Maximum height", bundle: .module))
            if maxWidth == nil && maxHeight == nil {
                issues.append(.init(.resize, .warning, String(localized: "No maximum set, so images keep their original size.", bundle: .module)))
            }
        case .exact:
            check(exactWidth, String(localized: "Width", bundle: .module))
            check(exactHeight, String(localized: "Height", bundle: .module))
            if !preserveAspectRatio {
                issues.append(.init(.resize, .warning, String(localized: "Images with a different shape will be stretched.", bundle: .module)))
            }
        case .widths:
            if widths.isEmpty {
                issues.append(.init(.widths, .error, String(localized: "Add at least one width.", bundle: .module)))
            }
            for width in widths {
                check(width, String(localized: "Width \(String(width))", bundle: .module), field: .widths)
            }
            if Set(widths).count != widths.count {
                issues.append(.init(.widths, .warning, String(localized: "Duplicate widths are exported once.", bundle: .module)))
            }
        }
        return issues
    }
}

extension Array where Element == ValidationIssue {
    public var hasErrors: Bool { contains { $0.severity == .error } }
    public func messages(for field: ValidationIssue.Field) -> [ValidationIssue] { filter { $0.field == field } }
}
