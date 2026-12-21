import Foundation
import CryptoKit

public enum JSONCoding {
    public static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.outputFormatting = [.sortedKeys]
        return e
    }()

    public static let decoder = JSONDecoder()

    public static func encode<T: Encodable>(_ value: T) -> Data {
        (try? encoder.encode(value)) ?? Data()
    }

    public static func encodeString<T: Encodable>(_ value: T) -> String {
        String(data: encode(value), encoding: .utf8) ?? ""
    }

    public static func decode<T: Decodable>(_ type: T.Type, from data: Data) -> T? {
        try? decoder.decode(type, from: data)
    }

    public static func decode<T: Decodable>(_ type: T.Type, fromString string: String) -> T? {
        guard let data = string.data(using: .utf8) else { return nil }
        return decode(type, from: data)
    }
}

public enum Hashing {
    public static func sha256Hex(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    public static func sha256Hex(ofFileAt url: URL) -> String? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return sha256Hex(data)
    }
}

public enum DayClock {
    private static func formatter(_ calendar: Calendar) -> DateFormatter {
        let f = DateFormatter()
        f.calendar = calendar
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = calendar.timeZone
        f.dateFormat = "yyyy-MM-dd"
        return f
    }

    public static func dayKey(for date: Date = Date(), calendar: Calendar = .current) -> String {
        formatter(calendar).string(from: date)
    }

    public static func date(fromDayKey key: String, calendar: Calendar = .current) -> Date? {
        formatter(calendar).date(from: key)
    }

    public static func addDays(_ days: Int, to dayKey: String, calendar: Calendar = .current) -> String {
        guard let date = date(fromDayKey: dayKey, calendar: calendar) else { return dayKey }
        let next = calendar.date(byAdding: .day, value: days, to: date) ?? date
        return formatter(calendar).string(from: next)
    }

    public static func dayDiff(from: String, to: String, calendar: Calendar = .current) -> Int {
        guard let a = date(fromDayKey: from, calendar: calendar),
              let b = date(fromDayKey: to, calendar: calendar) else { return 0 }
        return calendar.dateComponents([.day], from: a, to: b).day ?? 0
    }

    public static func weekdayLabel(forDayKey key: String) -> String {
        guard let date = date(fromDayKey: key) else { return "" }
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日 EEE"
        return f.string(from: date)
    }
}

public enum TextMatch {
    public static func matches(_ pattern: String, in text: String) -> Bool {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return false }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        return regex.firstMatch(in: text, options: [], range: range) != nil
    }

    public static func firstMatch(_ pattern: String, in text: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
        let ns = text as NSString
        guard let result = regex.firstMatch(in: text, options: [], range: NSRange(location: 0, length: ns.length)) else { return nil }
        return ns.substring(with: result.range)
    }
}

public enum WordNormalizer {
    public static func normalize(_ raw: String) -> String {
        var s = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        s = s.replacingOccurrences(of: "\u{2019}", with: "'")
        s = s.replacingOccurrences(of: "\u{2018}", with: "'")
        s = s.replacingOccurrences(of: "\u{201C}", with: "\"")
        s = s.replacingOccurrences(of: "\u{201D}", with: "\"")
        s = s.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        return s
    }
}

public enum MinutesFormat {
    public static func minutes(fromSeconds seconds: Int) -> Int {
        max(0, seconds) / 60
    }

    public static func mmss(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded()))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

public enum AppPaths {
    public static func defaultRoot() -> URL {
        if let override = ProcessInfo.processInfo.environment["ENGLISHOS_DATA_ROOT"], !override.isEmpty {
            return URL(fileURLWithPath: override, isDirectory: true)
        }
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("EnglishOS", isDirectory: true)
    }
}
