import CoreGraphics

/// The mascot on a screen `width` × `height` points, y down; the cat unless
/// another is picked, and called the cat throughout. Its head,
/// big, its chin below the bottom edge, and two front paws hooked over that
/// edge at its cheeks. Everything here is where the cat sits once it is up;
/// `drop(rise:)` says how far below that it is on the way. The home page draws
/// the same cat (`drawPaws` in site/lib/screen.ts).
public struct ScreenCatLayout: Sendable {
    public var width: Double
    public var height: Double
    public var mascot: Mascot

    public init(width: Double, height: Double, mascot: Mascot = .cat) {
        self.width = width
        self.height = height
        self.mascot = mascot
    }

    public enum Side: Double, CaseIterable, Sendable {
        case left = -1, right = 1
    }

    /// Head grid units (230 × 200) to points: the head is 70% of the screen wide.
    public var scale: Double { width * 0.7 / 230 }
    /// The unit a paw is drawn in, the hero cat's paw width.
    public var pawUnit: Double { 56 * scale }
    /// Where the ear tips are once the cat is up.
    public var top: Double { height - pawUnit * 0.76 - 132 * scale }

    /// How far below its place the cat is. `rise` is `LidCurves.catRise`: at 0
    /// the cat is a whole screen lower, out of sight; past 1 it overshoots.
    public func drop(rise: Double) -> Double { (1 - rise) * height }

    // MARK: - The head

    public var headTransform: CGAffineTransform {
        CGAffineTransform(translationX: width / 2 - 115 * scale, y: top).scaledBy(x: scale, y: scale)
    }

    /// Merged into one outline, since a head may be drawn as several shapes.
    /// The cat's is `Mascot.cat`, the same as `CatGlyph.head` and `CAT_HEAD`
    /// in site/lib/cat.ts: change one, change all three.
    public var head: CGPath {
        var t = headTransform
        let head = mascot.head.copy(using: &t) ?? mascot.head
        return head.union(head)
    }

    /// The area each marking colours, in the order they are drawn. Not cut to
    /// the head: a blurred one has to run on past the edge it is clipped at.
    public var markings: [CGPath] {
        mascot.markings.map { marking in
            var t = headTransform
            return marking.shape.copy(using: &t) ?? marking.shape
        }
    }

    // MARK: - The paws

    /// Out at the cheeks, gripping the bezel from outside: only their backs
    /// come over the bottom edge, the toes stay below it.
    public func pawTransform(_ side: Side) -> CGAffineTransform {
        CGAffineTransform(translationX: width / 2 + side.rawValue * width * 0.34, y: height - pawUnit * 0.2)
            .rotated(by: side.rawValue * 0.12)
            .scaledBy(x: pawUnit, y: pawUnit)
    }

    static let toeCentres = [-0.3, -0.1, 0.1, 0.3]
    static let toeY = 0.26

    /// The hero cat's mitt: a broad oval and four toes along its lower edge.
    public func paw(_ side: Side) -> CGPath {
        let t = pawTransform(side)
        let mitt = CGMutablePath()
        mitt.addEllipse(in: CGRect(x: -0.46, y: 0.06 - 0.3, width: 0.92, height: 0.6), transform: t)
        for x in Self.toeCentres where mascot.paws != .mitten {
            mitt.addEllipse(in: CGRect(x: x - 0.13, y: Self.toeY - 0.12, width: 0.26, height: 0.24), transform: t)
        }
        return mitt.union(mitt)
    }

    public var paws: CGPath {
        paw(.left).union(paw(.right))
    }

    /// The three dark lines between the toes, as segments to stroke `toeGapWidth` wide.
    public func toeGaps(_ side: Side) -> CGPath {
        let t = pawTransform(side)
        let path = CGMutablePath()
        for x in [-0.2, 0, 0.2] where mascot.paws != .mitten {
            path.move(to: CGPoint(x: x, y: 0.18), transform: t)
            path.addLine(to: CGPoint(x: x, y: 0.34), transform: t)
        }
        return path
    }

    public var toeGapWidth: Double { pawUnit * 0.035 }

    public func toes(_ side: Side) -> [CGPoint] {
        Self.toeCentres.map { CGPoint(x: $0, y: Self.toeY).applying(pawTransform(side)) }
    }

    // MARK: - Glass and light

    /// One outline for the glass: head and paws together.
    public var silhouette: CGPath { head.union(paws) }

    /// The edges that face up: the outline less itself moved down a touch.
    public func rim(of shape: CGPath) -> CGPath {
        var down = CGAffineTransform(translationX: 0, y: pawUnit * 0.035)
        return shape.subtracting(shape.copy(using: &down) ?? shape)
    }

    // MARK: - The eyes

    /// How far a pupil moves for a full look, in grid units. A slit's is the
    /// hero cat's; a big pupil goes just to the edge of the eye.
    public var lookReach: CGSize {
        if mascot.eyes.pupil != .slit {
            return CGSize(width: mascot.eyes.radii.width * 0.24, height: mascot.eyes.radii.height * 0.24)
        }
        return CGSize(width: 13 * mascot.eyeScale.width, height: 16 * mascot.eyeScale.height)
    }

    public var eyeCount: Int { mascot.eyes.centres.count }

    public func eye(_ index: Int) -> CGPath {
        var t = headTransform
        let eye = mascot.eye(index)
        return eye.copy(using: &t) ?? eye
    }

    /// The eye's centre in points.
    public func eyeCentre(_ index: Int) -> CGPoint { mascot.eyes.centres[index].applying(headTransform) }

    /// Both eyes' bounds in points, with the glints and pupils inside.
    public var eyesBounds: CGRect {
        (0..<eyeCount).map { eye($0).boundingBoxOfPath }.reduce(CGRect.null) { $0.union($1) }
    }

    /// The pupil, turned by `look` and cut to the eye, since at the far ends
    /// of a look its tips would poke past the lids.
    public func pupil(_ index: Int, look: CatLook) -> CGPath {
        let ahead = mascot.pupil(index)
        var turn = CGAffineTransform(translationX: look.x * lookReach.width, y: look.y * lookReach.height)
            .concatenating(headTransform)
        let moved = ahead.copy(using: &turn) ?? ahead
        return moved.intersection(eye(index))
    }

    /// The light caught in the eye. The cat's stays put; in the others it
    /// goes with the pupil, part of the way.
    public func glints(_ index: Int, look: CatLook) -> [CGPath] {
        let share = mascot.isCat ? 0 : 0.6
        var turn = CGAffineTransform(translationX: look.x * lookReach.width * share, y: look.y * lookReach.height * share)
            .concatenating(headTransform)
        return mascot.glints(index).map { $0.copy(using: &turn) ?? $0 }
    }

    /// How far `point` (screen points, y down) is from the nearer eye, in
    /// screen heights, with the cat at `rise`: the flood's own measure.
    public func floodDistance(to point: CGPoint, rise: Double) -> Double {
        let drop = drop(rise: rise)
        return (0..<eyeCount).map { index in
            let centre = eyeCentre(index)
            return hypot(point.x - centre.x, point.y - centre.y - drop) / height
        }.min() ?? .infinity
    }

    /// Where the cat looks for a pointer at `point` (screen points, y down)
    /// with the cat at `rise`: towards it, from between its eyes, all the way
    /// once the pointer is about its own head's width away, as on the hero cat.
    public func look(at point: CGPoint, rise: Double) -> CatLook {
        let eyes = mascot.eyes
        let centre = CGPoint(x: (eyes.left.x + eyes.right.x) / 2, y: (eyes.left.y + eyes.right.y) / 2).applying(headTransform)
        let reach = scale * 220
        let dx = (point.x - centre.x) / reach
        let dy = (point.y - centre.y - drop(rise: rise)) / reach
        return CatLook(x: min(1, max(-1, dx)), y: min(1, max(-1, dy)))
    }
}

/// Which way the pupils point: −1 to 1 on each axis, 0 straight ahead.
public struct CatLook: Sendable, Equatable {
    public var x: Double
    public var y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    public static let ahead = CatLook(x: 0, y: 0)
}
