import Foundation

// MARK: - Cached DateFormatters

enum DateFormatters {
    /// Medium date, short time (e.g., "Jan 1, 2024 at 2:30 PM")
    static let mediumDateTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()

    /// Short date format (e.g., "MMM d, yyyy")
    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter
    }()

    /// Time only format (e.g., "HH:mm")
    static let time: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    /// Long date, short time (e.g., "January 1, 2024 at 2:30 PM")
    static let longDateTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .short
        return formatter
    }()

    /// Medium date only (e.g., "Jan 1, 2024")
    static let mediumDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()

    /// ISO-style date for filenames (e.g., "yyyy-MM-dd")
    static let fileDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    /// Short date and time for compact display
    static let shortDateTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter
    }()
}

// MARK: - Altitude Formatting

enum AltitudeFormatter {
    private static let numberFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter
    }()

    /// Format altitude in meters as a display string (e.g., "4,500m")
    static func format(_ meters: Double, withUnit unit: String = "m") -> String {
        if let formatted = numberFormatter.string(from: NSNumber(value: meters)) {
            return "\(formatted)\(unit)"
        }
        return "\(Int(meters))\(unit)"
    }

    /// Format altitude in meters with a space before the unit (e.g., "4,500 m")
    static func formatWithSpace(_ meters: Double) -> String {
        format(meters, withUnit: " m")
    }
}
