import CoreGraphics
import Foundation

/// A mascot someone made, as one JSON file. The format, and every limit
/// checked here, is written up for the person and their AI agent in
/// Resources/MascotKit/GUIDE.md: change one, change the other.
public enum MascotFile {
    /// What is wrong, in words that can be handed back to whoever drew it.
    public struct Problem: LocalizedError, Equatable {
        public let message: String
        public var errorDescription: String? { message }

        init(_ message: String) { self.message = message }
    }

    public static let format = 1
    public static let maxBytes = 256 * 1024
    static let maxMarkings = 64

    public static func read(_ data: Data, id: String) throws -> Mascot {
        guard data.count <= maxBytes else { throw Problem("The file is over \(maxBytes / 1024) KB. Draw with fewer, simpler paths.") }
        let raw: Raw
        do {
            raw = try JSONDecoder().decode(Raw.self, from: data)
        } catch let error as DecodingError {
            throw Problem(describe(error))
        }
        guard raw.format == format else { throw Problem("“format” is \(raw.format), and this version of NoSleep reads \(format).") }

        let name = raw.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard (1...40).contains(name.count) else { throw Problem("“name” has to be 1 to 40 characters long.") }

        let head = try path(raw.head, "head")
        let box = head.boundingBoxOfPath
        let grid = CGRect(origin: .zero, size: Mascot.grid)
        guard grid.insetBy(dx: -1, dy: -1).contains(box) else {
            throw Problem("“head” leaves the 230 × 200 grid: it spans x \(span(box.minX, box.maxX)), y \(span(box.minY, box.maxY)).")
        }
        guard box.width >= 100, box.height >= 100 else { throw Problem("“head” is too small. Make it at least 100 wide and 100 tall.") }

        return Mascot(
            id: id, name: name, head: head,
            eyes: try eyes(raw.eyes, on: head),
            colors: Mascot.Colors(body: try color(raw.colors.body, "colors.body"), shade: try color(raw.colors.shade, "colors.shade"),
                                  eyes: try color(raw.colors.eyes, "colors.eyes"), pupils: try color(raw.colors.pupils, "colors.pupils"),
                                  paws: try raw.colors.paws.map { try color($0, "colors.paws") }),
            markings: try markings(raw.markings ?? []),
            paws: try choice(raw.paws ?? "paw", "paws"),
            tail: try choice(raw.tail ?? "none", "tail")
        )
    }

    // MARK: - The parts

    private static func eyes(_ raw: Raw.Eyes, on head: CGPath) throws -> Mascot.Eyes {
        guard (16...100).contains(raw.width), (16...100).contains(raw.height) else {
            throw Problem("“eyes.width” and “eyes.height” have to be between 16 and 100.")
        }
        let eyes = Mascot.Eyes(
            left: CGPoint(x: raw.left.x, y: raw.left.y), right: CGPoint(x: raw.right.x, y: raw.right.y),
            radii: CGSize(width: raw.width / 2, height: raw.height / 2),
            shape: try choice(raw.shape ?? "round", "eyes.shape"), pupil: try choice(raw.pupil ?? "round", "eyes.pupil")
        )
        guard eyes.left.x + raw.width <= eyes.right.x else { throw Problem("The eyes overlap, or “eyes.left” is not on the left.") }
        for (name, centre) in [("left", eyes.left), ("right", eyes.right)] {
            guard head.contains(centre) else { throw Problem("“eyes.\(name)” is outside the head.") }
            // Lower than this they are under the bottom edge of the screen.
            guard centre.y + raw.height / 2 <= 170 else { throw Problem("“eyes.\(name)” reaches below y 170, which is off the bottom of the screen.") }
        }
        return eyes
    }

    private static func markings(_ raw: [Raw.Marking]) throws -> [Mascot.Marking] {
        guard raw.count <= maxMarkings else { throw Problem("There are \(raw.count) markings. The most is \(maxMarkings).") }
        return try raw.enumerated().map { index, marking in
            let field = "markings[\(index)]"
            if let line = marking.line, !(1...40).contains(line) { throw Problem("“\(field).line” has to be between 1 and 40.") }
            if let opacity = marking.opacity, !(0.05...1).contains(opacity) { throw Problem("“\(field).opacity” has to be between 0.05 and 1.") }
            if let blur = marking.blur, !(0...20).contains(blur) { throw Problem("“\(field).blur” has to be between 0 and 20.") }
            return Mascot.Marking(path: try path(marking.path, "\(field).path"), color: try color(marking.color, "\(field).color"),
                                  fade: try marking.fade.map { try color($0, "\(field).fade") },
                                  line: marking.line, opacity: marking.opacity ?? 1, blur: marking.blur ?? 0, menuBar: marking.menuBar ?? false)
        }
    }

    private static func path(_ text: String, _ field: String) throws -> CGPath {
        do {
            return try SVGPath.parse(text)
        } catch let failure as SVGPath.Failure {
            throw Problem("“\(field)” is not a path NoSleep can read: \(failure).")
        }
    }

    private static func color(_ text: String, _ field: String) throws -> UInt32 {
        let digits = text.dropFirst()
        guard text.hasPrefix("#"), digits.count == 6, digits.allSatisfy(\.isHexDigit), let value = UInt32(digits, radix: 16) else {
            throw Problem("“\(field)” has to be a colour like #4a3726, not “\(text.prefix(20))”.")
        }
        return value
    }

    private static func choice<Choice: RawRepresentable & CaseIterable>(_ text: String, _ field: String) throws -> Choice
    where Choice.RawValue == String {
        if let choice = Choice(rawValue: text) { return choice }
        let known = Choice.allCases.map(\.rawValue).joined(separator: ", ")
        throw Problem("“\(field)” is “\(text.prefix(20))”. It can be: \(known).")
    }

    private static func span(_ from: Double, _ to: Double) -> String {
        "\(Int(from.rounded(.down))) to \(Int(to.rounded(.up)))"
    }

    private static func describe(_ error: DecodingError) -> String {
        func field(_ path: [CodingKey]) -> String {
            path.reduce("") { text, key in
                if let index = key.intValue { return "\(text)[\(index)]" }
                return text.isEmpty ? key.stringValue : "\(text).\(key.stringValue)"
            }
        }
        switch error {
        case .keyNotFound(let key, let context): return "“\(field(context.codingPath + [key]))” is missing."
        case .typeMismatch(_, let context), .valueNotFound(_, let context):
            return context.codingPath.isEmpty ? "The file has to hold one JSON object." : "“\(field(context.codingPath))” is the wrong kind of value."
        default: return "The file is not valid JSON."
        }
    }

    private struct Raw: Decodable {
        struct Point: Decodable { var x: Double, y: Double }
        struct Eyes: Decodable { var left: Point, right: Point, width: Double, height: Double, shape: String?, pupil: String? }
        struct Colors: Decodable { var body: String, shade: String, eyes: String, pupils: String, paws: String? }
        struct Marking: Decodable {
            var path: String, color: String, fade: String?, line: Double?, opacity: Double?, blur: Double?, menuBar: Bool?
        }

        var format: Int
        var name: String
        var head: String
        var eyes: Eyes
        var colors: Colors
        var markings: [Marking]?
        var paws: String?
        var tail: String?
    }
}
