import CoreGraphics
import Foundation

/// Reads the `d` of an SVG path, the one drawing format every design tool and
/// every AI agent can write. All of SVG's commands, absolute and relative.
public enum SVGPath {
    public struct Failure: Error, Equatable, CustomStringConvertible {
        public let description: String
    }

    /// More than any mascot needs; past this a file is a traced photo, and
    /// the boolean operations on it would stall the overlay.
    static let maxCommands = 4000

    public static func parse(_ text: String) throws -> CGPath {
        var scanner = Scanner(text)
        let path = CGMutablePath()
        var point = CGPoint.zero, start = CGPoint.zero
        /// The last curve's second control point, for S and T to mirror.
        var cubic: CGPoint?, quad: CGPoint?
        var command: Character?
        var count = 0

        while let next = scanner.command(after: command) {
            count += 1
            guard count <= maxCommands else { throw Failure(description: "it has more than \(maxCommands) commands") }
            if count == 1, next != "M", next != "m" { throw Failure(description: "it has to start with M") }
            let relative = next.isLowercase
            func to(_ x: Double, _ y: Double) -> CGPoint {
                relative ? CGPoint(x: point.x + x, y: point.y + y) : CGPoint(x: x, y: y)
            }
            var newCubic: CGPoint?, newQuad: CGPoint?
            switch next.uppercased() {
            case "M":
                point = to(try scanner.number(), try scanner.number())
                start = point
                path.move(to: point)
            case "L":
                point = to(try scanner.number(), try scanner.number())
                path.addLine(to: point)
            case "H":
                let x = try scanner.number()
                point.x = relative ? point.x + x : x
                path.addLine(to: point)
            case "V":
                let y = try scanner.number()
                point.y = relative ? point.y + y : y
                path.addLine(to: point)
            case "C", "S":
                let first: CGPoint
                if next.uppercased() == "C" {
                    first = to(try scanner.number(), try scanner.number())
                } else {
                    first = cubic.map { CGPoint(x: 2 * point.x - $0.x, y: 2 * point.y - $0.y) } ?? point
                }
                let second = to(try scanner.number(), try scanner.number())
                point = to(try scanner.number(), try scanner.number())
                path.addCurve(to: point, control1: first, control2: second)
                newCubic = second
            case "Q", "T":
                let control: CGPoint
                if next.uppercased() == "Q" {
                    control = to(try scanner.number(), try scanner.number())
                } else {
                    control = quad.map { CGPoint(x: 2 * point.x - $0.x, y: 2 * point.y - $0.y) } ?? point
                }
                point = to(try scanner.number(), try scanner.number())
                path.addQuadCurve(to: point, control: control)
                newQuad = control
            case "A":
                let rx = try scanner.number(), ry = try scanner.number(), turn = try scanner.number()
                let large = try scanner.flag(), sweep = try scanner.flag()
                let end = to(try scanner.number(), try scanner.number())
                addArc(to: path, from: point, end: end, rx: abs(rx), ry: abs(ry), turn: turn * .pi / 180, large: large, sweep: sweep)
                point = end
            case "Z":
                path.closeSubpath()
                point = start
            default:
                throw Failure(description: "“\(next)” is not a path command")
            }
            cubic = newCubic
            quad = newQuad
            command = next
        }
        guard scanner.isAtEnd else { throw Failure(description: "it can't be read from “\(scanner.rest)”") }
        guard count > 0 else { throw Failure(description: "it is empty") }
        return path
    }

    /// SVG's endpoint arc (SVG 1.1, F.6.5) as cubic curves, a quarter turn at most each.
    private static func addArc(to path: CGMutablePath, from: CGPoint, end: CGPoint, rx: Double, ry: Double,
                               turn: Double, large: Bool, sweep: Bool) {
        guard from != end else { return }
        guard rx > 0, ry > 0 else { return path.addLine(to: end) }
        let dx = (from.x - end.x) / 2, dy = (from.y - end.y) / 2
        let x = cos(turn) * dx + sin(turn) * dy, y = -sin(turn) * dx + cos(turn) * dy
        // Radii too short to reach are scaled up until they do.
        let grow = max(1, (x * x / (rx * rx) + y * y / (ry * ry)).squareRoot())
        let a = rx * grow, b = ry * grow
        let over = a * a * y * y + b * b * x * x
        let k = (max(0, a * a * b * b - over) / over).squareRoot() * (large == sweep ? -1 : 1)
        let cx = k * a * y / b, cy = -k * b * x / a
        let first = atan2((y - cy) / b, (x - cx) / a)
        var sweepAngle = atan2((-y - cy) / b, (-x - cx) / a) - first
        if sweep, sweepAngle < 0 { sweepAngle += 2 * .pi }
        if !sweep, sweepAngle > 0 { sweepAngle -= 2 * .pi }

        let place = CGAffineTransform(translationX: (from.x + end.x) / 2, y: (from.y + end.y) / 2)
            .rotated(by: turn).translatedBy(x: cx, y: cy).scaledBy(x: a, y: b)
        let pieces = max(1, Int((abs(sweepAngle) / (.pi / 2)).rounded(.up)))
        let step = sweepAngle / Double(pieces)
        let handle = 4.0 / 3 * tan(step / 4)
        for piece in 0..<pieces {
            let t = first + Double(piece) * step, u = t + step
            path.addCurve(
                to: piece == pieces - 1 ? end : CGPoint(x: cos(u), y: sin(u)).applying(place),
                control1: CGPoint(x: cos(t) - handle * sin(t), y: sin(t) + handle * cos(t)).applying(place),
                control2: CGPoint(x: cos(u) + handle * sin(u), y: sin(u) - handle * cos(u)).applying(place)
            )
        }
    }

    private struct Scanner {
        private let text: [Character]
        private var index = 0

        init(_ text: String) { self.text = Array(text) }

        var isAtEnd: Bool { index >= text.count }
        var rest: String { String(text[index...].prefix(12)) }

        private mutating func skipSeparators() {
            while index < text.count, text[index].isWhitespace || text[index] == "," { index += 1 }
        }

        /// The next command letter, or the last one again when numbers follow
        /// it directly, as SVG allows; after a move that means a line.
        mutating func command(after last: Character?) -> Character? {
            skipSeparators()
            guard index < text.count else { return nil }
            let character = text[index]
            if character.isASCII, character.isLetter {
                index += 1
                return character
            }
            guard let last, last != "Z", last != "z", character.isNumber || "+-.".contains(character) else { return nil }
            return last == "M" ? "L" : last == "m" ? "l" : last
        }

        mutating func number() throws -> Double {
            skipSeparators()
            let start = index
            if index < text.count, "+-".contains(text[index]) { index += 1 }
            var dot = false
            while index < text.count, Self.isDigit(text[index]) || (text[index] == "." && !dot) {
                if text[index] == "." { dot = true }
                index += 1
            }
            if index < text.count, "eE".contains(text[index]) {
                var end = index + 1
                if end < text.count, "+-".contains(text[end]) { end += 1 }
                if end < text.count, Self.isDigit(text[end]) {
                    while end < text.count, Self.isDigit(text[end]) { end += 1 }
                    index = end
                }
            }
            guard let value = Double(String(text[start..<index])), abs(value) <= 10_000 else {
                index = start
                throw Failure(description: isAtEnd ? "it ends in the middle of a command" : "a number was expected at “\(rest)”")
            }
            return value
        }

        /// An arc's flags may be run together with what follows: "a5 5 0 0110 10".
        mutating func flag() throws -> Bool {
            skipSeparators()
            guard index < text.count, text[index] == "0" || text[index] == "1" else {
                throw Failure(description: "an arc's flags have to be 0 or 1")
            }
            defer { index += 1 }
            return text[index] == "1"
        }

        private static func isDigit(_ character: Character) -> Bool { character >= "0" && character <= "9" }
    }
}
