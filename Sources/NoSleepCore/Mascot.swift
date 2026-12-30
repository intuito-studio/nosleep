@preconcurrency import CoreGraphics
import Foundation

/// Who comes up as the lid closes and sits in the menu bar. Drawn as paths on
/// a 230 × 200 grid, y down, so one drawing is sharp at 16 points and at the
/// width of the screen.
public struct Mascot: Sendable, Equatable, Identifiable {
    public static let grid = CGSize(width: 230, height: 200)

    public enum EyeShape: String, Sendable, CaseIterable { case round, square }
    public enum Pupil: String, Sendable, CaseIterable { case slit, round, square, none }
    /// What hooks over the edge of the screen and swats at the pointer.
    public enum Paws: String, Sendable, CaseIterable { case paw, claw, hand, mitten }
    /// What lashes when it loses patience. Without one, only the 💢 shows.
    public enum Tail: String, Sendable, CaseIterable { case slim, tapered, none }

    public struct Eyes: Sendable, Equatable {
        public var left: CGPoint
        public var right: CGPoint
        public var radii: CGSize
        public var shape: EyeShape
        public var pupil: Pupil

        public var centres: [CGPoint] { [left, right] }
    }

    /// 0xRRGGBB, sRGB. The body fades into the shade towards the chin.
    public struct Colors: Sendable, Equatable {
        public var body: UInt32
        public var shade: UInt32
        public var eyes: UInt32
        public var pupils: UInt32
        /// The shade, unless the hands are not the colour of the head.
        public var paws: UInt32?
    }

    /// Something on the face: filled, or drawn as a line `line` units wide.
    /// With `menuBar`, it is also cut out of the menu bar's silhouette.
    public struct Marking: Sendable, Equatable {
        public var path: CGPath
        public var color: UInt32
        /// Its colour at the bottom, when it fades down to another.
        public var fade: UInt32?
        public var line: Double?
        public var opacity = 1.0
        /// How soft its edge is, in grid units: blush, a sheen, a shadow.
        public var blur = 0.0
        public var menuBar = false

        /// The area it colours.
        public var shape: CGPath {
            guard let line else { return path }
            return path.copy(strokingWithWidth: line, lineCap: .round, lineJoin: .round, miterLimit: 1)
        }
    }

    public var id: String
    public var name: String
    public var head: CGPath
    public var eyes: Eyes
    public var colors: Colors
    public var markings: [Marking] = []
    public var paws: Paws
    public var tail: Tail

    public var isCat: Bool { id == "cat" }

    // MARK: - Shapes on the grid

    public func eye(_ index: Int) -> CGPath {
        let centre = eyes.centres[index], r = eyes.radii
        let rect = CGRect(x: centre.x - r.width, y: centre.y - r.height, width: 2 * r.width, height: 2 * r.height)
        switch eyes.shape {
        case .round: return CGPath(ellipseIn: rect, transform: nil)
        case .square:
            let corner = min(r.width, r.height) * 0.35
            return CGPath(roundedRect: rect, cornerWidth: corner, cornerHeight: corner, transform: nil)
        }
    }

    /// How big the eyes are next to the cat's, which the rest is measured from.
    public var eyeScale: CGSize { CGSize(width: eyes.radii.width / 29, height: eyes.radii.height / 45) }

    /// The pupil looking straight ahead: `size` of the eye across, big and
    /// dark unless it is a slit, which has its own proportions.
    public func pupil(_ index: Int, size: Double = 0.74) -> CGPath {
        let centre = eyes.centres[index]
        let r = CGSize(width: eyes.radii.width * size, height: eyes.radii.height * size)
        let box = CGRect(x: centre.x - r.width, y: centre.y - r.height, width: 2 * r.width, height: 2 * r.height)
        switch eyes.pupil {
        case .round: return CGPath(ellipseIn: box, transform: nil)
        case .square:
            let corner = min(r.width, r.height) * 0.35
            return CGPath(roundedRect: box, cornerWidth: corner, cornerHeight: corner, transform: nil)
        case .none: return CGMutablePath()
        case .slit:
            let s = eyeScale, cx = centre.x
            let top = centre.y - 32 * s.height, bottom = centre.y + 32 * s.height, mid = centre.y
            let w = 6.2 * s.width, tip = 2.4 * s.width, bend = 20 * s.height
            let slit = CGMutablePath()
            slit.move(to: CGPoint(x: cx, y: top))
            slit.addCurve(to: CGPoint(x: cx + w, y: mid), control1: CGPoint(x: cx + tip, y: top), control2: CGPoint(x: cx + w, y: top + bend))
            slit.addCurve(to: CGPoint(x: cx, y: bottom), control1: CGPoint(x: cx + w, y: bottom - bend), control2: CGPoint(x: cx + tip, y: bottom))
            slit.addCurve(to: CGPoint(x: cx - w, y: mid), control1: CGPoint(x: cx - tip, y: bottom), control2: CGPoint(x: cx - w, y: bottom - bend))
            slit.addCurve(to: CGPoint(x: cx, y: top), control1: CGPoint(x: cx - w, y: top + bend), control2: CGPoint(x: cx - tip, y: top))
            slit.closeSubpath()
            return slit
        }
    }

    /// The light caught in the eye. The cat has one small glint; the others a
    /// big one high up and a little one across from it, which is what makes
    /// them look alive.
    public func glints(_ index: Int) -> [CGPath] {
        let c = eyes.centres[index], r = eyes.radii
        if isCat {
            let t = CGAffineTransform(translationX: c.x - 10, y: c.y - 22).rotated(by: -0.3)
            return [CGPath(ellipseIn: CGRect(x: -5, y: -7, width: 10, height: 14), transform: [t])]
        }
        func oval(_ x: Double, _ y: Double, _ width: Double, _ height: Double) -> CGPath {
            CGPath(ellipseIn: CGRect(x: x - width, y: y - height, width: 2 * width, height: 2 * height), transform: nil)
        }
        return [oval(c.x - r.width * 0.26, c.y - r.height * 0.36, r.width * 0.27, r.height * 0.25),
                oval(c.x + r.width * 0.3, c.y + r.height * 0.34, r.width * 0.13, r.width * 0.13)]
    }

    /// A shut eye: a curve hanging where the eye was, to stroke `lidWidth` wide.
    public func lid(_ index: Int) -> CGPath {
        let centre = eyes.centres[index], s = eyeScale.width
        let path = CGMutablePath()
        path.move(to: CGPoint(x: centre.x - 25 * s, y: centre.y + 2))
        path.addCurve(to: CGPoint(x: centre.x + 25 * s, y: centre.y + 2),
                      control1: CGPoint(x: centre.x - 12 * s, y: centre.y + 22 * s),
                      control2: CGPoint(x: centre.x + 12 * s, y: centre.y + 22 * s))
        return path
    }

    /// Never thinner than still shows in a 16-point menu bar icon.
    public var lidWidth: Double { max(14 * eyeScale.width, 9) }

    // MARK: - Light

    /// How much of the coat's colour is in the glass. The cat's brown is a
    /// tint; the drawn ones lose their shading if the desktop shows through.
    public var coatOpacity: Double { isCat ? 0.5 : 0.92 }

    /// The colours of a foreleg or a tail, top and bottom.
    public var limb: (top: UInt32, bottom: UInt32) {
        guard let paws = colors.paws else { return (colors.body, colors.shade) }
        return (Self.mix(paws, 0xffffff, 0.2), paws)
    }

    /// `share` of the way from one colour to another.
    public static func mix(_ from: UInt32, _ to: UInt32, _ share: Double) -> UInt32 {
        [16, 8, 0].reduce(0) { mixed, shift in
            let a = Double((from >> shift) & 0xff), b = Double((to >> shift) & 0xff)
            return mixed | UInt32((a + (b - a) * share).rounded()) << shift
        }
    }

    /// The light of its eyes as it floods the screen, in linear light: at the
    /// eyes, and out at the edges. The cat's is the home page's amber; the
    /// others' is their eye colour as bright as it goes, deepening outwards.
    public var flood: (near: SIMD3<Double>, far: SIMD3<Double>) {
        if isCat { return (LidCurves.floodNear, LidCurves.floodFar) }
        let eyes = Self.linear(colors.eyes)
        let near = eyes / max(eyes.max(), 0.001)
        return (near, near * near)
    }

    static func linear(_ hex: UInt32) -> SIMD3<Double> {
        func channel(_ shift: UInt32) -> Double {
            let c = Double((hex >> shift) & 0xff) / 255
            return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return SIMD3(channel(16), channel(8), channel(0))
    }
}
