import CoreGraphics
import Foundation
import Testing
@testable import NoSleepCore

private let kit = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    .appendingPathComponent("Resources/MascotKit")

@Suite("The mascots that ship")
struct BuiltInMascotTests {
    @Test("The cat comes first, and no two mascots share an id or a name")
    func distinct() {
        #expect(Mascot.builtIn.first == .cat)
        #expect(Set(Mascot.builtIn.map(\.id)).count == Mascot.builtIn.count)
        #expect(Set(Mascot.builtIn.map(\.name)).count == Mascot.builtIn.count)
    }

    @Test("Every head stays on the grid with both eyes in it, clear of the bottom of the screen", arguments: Mascot.builtIn)
    func fits(mascot: Mascot) {
        let grid = CGRect(origin: .zero, size: Mascot.grid).insetBy(dx: -1, dy: -1)
        #expect(grid.contains(mascot.head.boundingBoxOfPath), "\(mascot.name): \(mascot.head.boundingBoxOfPath)")
        for index in mascot.eyes.centres.indices {
            #expect(mascot.head.contains(mascot.eyes.centres[index]))
            #expect(mascot.eye(index).boundingBoxOfPath.maxY <= 170)
        }
    }

    @Test("Pupils never leave the eye or vanish, however far the pointer goes", arguments: Mascot.builtIn.filter { $0.eyes.pupil != .none })
    func pupils(mascot: Mascot) {
        let layout = ScreenCatLayout(width: 1512, height: 982, mascot: mascot)
        for index in 0..<layout.eyeCount {
            for x in [-1.0, 0, 1] {
                for y in [-1.0, 0, 1] {
                    let pupil = layout.pupil(index, look: CatLook(x: x, y: y)).boundingBoxOfPath
                    #expect(layout.eye(index).boundingBoxOfPath.insetBy(dx: -0.5, dy: -0.5).contains(pupil))
                    #expect(pupil.width > 3 * layout.scale && pupil.height > 8 * layout.scale)
                }
            }
        }
    }

    @Test("Every mascot is hidden below the screen until the lid starts down", arguments: Mascot.builtIn)
    func hidden(mascot: Mascot) {
        let layout = ScreenCatLayout(width: 1512, height: 982, mascot: mascot)
        #expect(layout.silhouette.boundingBoxOfPath.minY + layout.drop(rise: 0) >= 982)
    }

    @Test("Only the cat's eyes flood the screen in the home page's amber")
    func flood() {
        #expect(Mascot.cat.flood.near == LidCurves.floodColour(distance: 0))
        #expect(Mascot.fizzle.flood.near != Mascot.cat.flood.near)
    }

    @Test("However dark a mascot's eyes, their light is bright enough to flood the screen", arguments: Mascot.builtIn)
    func bright(mascot: Mascot) {
        #expect(abs(mascot.flood.near.max() - 1) < 1e-9)
    }
}

@Suite("Paws and tails other than the cat's")
struct MascotLimbTests {
    @Test("Every kind of paw touches the pointer with its tip and hides before and after", arguments: Mascot.Paws.allCases)
    func paws(paws: Mascot.Paws) {
        let pointer = CGPoint(x: 756, y: 300)
        let swat = PawSwat(width: 1512, height: 982, pointer: pointer, strength: 1, paws: paws)
        let bounds = swat.silhouette.boundingBoxOfPath
        #expect(abs(bounds.minY - pointer.y) < swat.unit * 0.05)
        #expect(bounds.minY + swat.offset(reach: 0, bounds: bounds).height >= 982)
    }

    @Test("A tapered tail is heavy at the base, fine at the tip, and never shows its lower end")
    func tapered() {
        let tail = TailSwish(width: 1512, height: 982, fromLeft: true, along: 0.5, tail: .tapered)
        let shape = tail.silhouette
        func width(at y: Double) -> Double {
            shape.intersection(CGPath(rect: CGRect(x: 0, y: y, width: 1512, height: 1), transform: nil)).boundingBoxOfPath.width
        }
        #expect(width(at: 980) > 3 * width(at: 982 - 2.3 * tail.unit))
        #expect(shape.boundingBoxOfPath.maxY > 982 + 0.4 * tail.unit)
    }
}

@Suite("Reading a mascot someone made")
struct MascotFileTests {
    private func example() throws -> [String: Any] {
        let data = try Data(contentsOf: kit.appendingPathComponent("example-sprout.json"))
        return try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
    }

    /// The message for the example with `change` made to it.
    private func problem(_ change: (inout [String: Any]) -> Void) throws -> String {
        var file = try example()
        change(&file)
        let data = try JSONSerialization.data(withJSONObject: file)
        do {
            _ = try MascotFile.read(data, id: "test")
            return ""
        } catch let problem as MascotFile.Problem {
            return problem.message
        }
    }

    @Test("The kit's example is the Sprout that ships")
    func exampleIsSprout() throws {
        let data = try Data(contentsOf: kit.appendingPathComponent("example-sprout.json"))
        #expect(try MascotFile.read(data, id: "sprout") == .sprout)
    }

    @Test("The kit's blank mascot has every field but is refused until it is filled in")
    func blank() throws {
        let data = try Data(contentsOf: kit.appendingPathComponent("mascot.json"))
        #expect(throws: MascotFile.Problem("“name” has to be 1 to 40 characters long.")) { try MascotFile.read(data, id: "test") }
        let blank = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(try Set(blank.keys) == Set(example().keys))
    }

    @Test("A mistake is named by its field, so an AI agent can fix it from the message")
    func messages() throws {
        #expect(try problem { $0["head"] = nil } == "“head” is missing.")
        #expect(try problem { $0["head"] = "" }.contains("“head”"))
        #expect(try problem { $0["head"] = "M0 0 L10" }.contains("“head”"))
        #expect(try problem { $0["head"] = "M-20 0 H230 V200 H-20 Z" }.contains("230 × 200"))
        #expect(try problem { $0["head"] = "M50 50 H100 V100 H50 Z" }.contains("too small"))
        #expect(try problem { $0["format"] = 2 }.contains("“format”"))
        #expect(try problem { $0["paws"] = "flipper" }.contains("paw, claw, hand, mitten"))
        #expect(try problem { $0["colors"] = ["body": "red", "shade": "#000000", "eyes": "#ffffff", "pupils": "#000000"] }.contains("“colors.body”"))
        #expect(try problem { $0["markings"] = [["path": "M0 0 L9 9", "color": "#ffffff"], ["path": "M0 0 L9 9"]] } == "“markings[1].color” is missing.")
        #expect(try problem { $0["markings"] = [["path": "M0 0 L9 9", "color": "#ffffff", "opacity": 40] as [String: Any]] }.contains("markings[0].opacity"))
        #expect(try problem { $0["markings"] = [["path": "M0 0 L9 9", "color": "#ffffff", "blur": 90] as [String: Any]] }.contains("markings[0].blur"))
        #expect(try problem { $0["eyes"] = ["left": ["x": 2, "y": 2], "right": ["x": 150, "y": 110], "width": 40, "height": 40] as [String: Any] }.contains("outside the head"))
        #expect(try problem { $0["eyes"] = ["left": ["x": 100, "y": 110], "right": ["x": 120, "y": 110], "width": 40, "height": 40] as [String: Any] }.contains("overlap"))
    }

    @Test("Something that isn't a mascot at all is refused, not crashed on")
    func rubbish() {
        for text in ["", "[]", "null", "{", "<svg/>"] {
            #expect(throws: MascotFile.Problem.self) { try MascotFile.read(Data(text.utf8), id: "test") }
        }
        #expect(throws: MascotFile.Problem.self) { try MascotFile.read(Data(count: MascotFile.maxBytes + 1), id: "test") }
    }

    @Test("The markings, paws and tail can be left out")
    func optional() throws {
        #expect(try problem { $0["markings"] = nil; $0["paws"] = nil; $0["tail"] = nil } == "")
    }

    @Test("The guide names every choice the file format has")
    func guide() throws {
        let guide = try String(contentsOf: kit.appendingPathComponent("GUIDE.md"), encoding: .utf8)
        let choices = Mascot.Paws.allCases.map(\.rawValue) + Mascot.Tail.allCases.map(\.rawValue)
            + Mascot.Pupil.allCases.map(\.rawValue) + Mascot.EyeShape.allCases.map(\.rawValue)
        for choice in choices { #expect(guide.contains("`\(choice)`")) }
    }
}

@Suite("Reading SVG path data")
struct SVGPathTests {
    private func box(_ text: String) throws -> CGRect { try SVGPath.parse(text).boundingBoxOfPath }

    @Test("Relative commands, repeated numbers and missing separators mean what they do in SVG")
    func shorthand() throws {
        let square = CGRect(x: 10, y: 10, width: 20, height: 20)
        for text in ["M10 10H30V30H10Z", "m10,10h20v20h-20z", "M10 10 30 10 30 30 10 30Z", "m10 10l20 0 0 20-20 0z", "M1e1 10L30 1.0e1 30 30 10 30z"] {
            #expect(try box(text) == square, "\(text)")
        }
        #expect(try box("M0 0L.5.5") == CGRect(x: 0, y: 0, width: 0.5, height: 0.5))
    }

    @Test("Two half-turn arcs make a circle, flags run together or not")
    func arcs() throws {
        for text in ["M0 50A50 50 0 0 1 100 50A50 50 0 0 1 0 50Z", "M0 50a50 50 0 01100 0a50 50 0 01-100 0z"] {
            let circle = try box(text)
            #expect(abs(circle.minX) < 0.1 && abs(circle.minY) < 0.1, "\(text)")
            #expect(abs(circle.maxX - 100) < 0.1 && abs(circle.maxY - 100) < 0.1, "\(text)")
        }
    }

    @Test("The sweep flag picks the side an arc bulges to")
    func sweep() throws {
        #expect(try box("M0 0A50 50 0 0 1 100 0").minY < -49)
        #expect(try box("M0 0A50 50 0 0 0 100 0").maxY > 49)
    }

    @Test("Smooth curves mirror the last control point")
    func smooth() throws {
        #expect(try SVGPath.parse("M0 0C0 10 10 10 10 0S20-10 20 0") == SVGPath.parse("M0 0C0 10 10 10 10 0C10-10 20-10 20 0"))
        #expect(try SVGPath.parse("M0 0Q5 10 10 0T20 0") == SVGPath.parse("M0 0Q5 10 10 0Q15-10 20 0"))
    }

    @Test("Anything that is not path data is refused")
    func refused() {
        for text in ["", "   ", "L10 10", "M", "M10", "M10 10 L", "M10 10 X5", "M10 10 L5 five", "M10 10 Z 5 5", "Mnan 0", "M0 0 A5 5 0 2 0 9 9", "M1e9 0"] {
            #expect(throws: SVGPath.Failure.self, "\(text)") { try SVGPath.parse(text) }
        }
    }
}
