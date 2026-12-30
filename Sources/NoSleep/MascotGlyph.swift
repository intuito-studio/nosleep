import AppKit
import NoSleepCore

/// The mascot's head at menu bar and badge size. The cat has its own drawing,
/// `CatGlyph`, which `make icon` also compiles.
struct MascotGlyph {
    let mascot: Mascot
    let awake: Bool

    private var cat: CatGlyph { awake ? .awake : .asleep }

    /// A template: black where it shows, the eyes and the markings that ask
    /// for it cut out, so the menu bar colours it like every other icon.
    func menuBarImage(points: CGFloat = 16) -> NSImage {
        if mascot.isCat { return cat.menuBarImage(points: points) }
        return image(points: points, template: true, drawSilhouette)
    }

    /// For the panel's round button and Settings: a template asleep, in colour awake.
    func badgeImage(points: CGFloat) -> NSImage {
        if mascot.isCat { return cat.badgeImage(points: points) }
        return image(points: points, template: !awake, awake ? drawInColour : drawSilhouette)
    }

    private func image(points: CGFloat, template: Bool, _ draw: @escaping (CGContext) -> Void) -> NSImage {
        let grid = Mascot.grid
        let image = NSImage(size: NSSize(width: points * grid.width / grid.height, height: points), flipped: true) { rect in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            context.translateBy(x: rect.minX, y: rect.minY)
            context.scaleBy(x: rect.width / grid.width, y: rect.height / grid.height)
            draw(context)
            return true
        }
        image.isTemplate = template
        return image
    }

    private func drawSilhouette(in context: CGContext) {
        fill(mascot.head, 0x000000, in: context)
        context.setBlendMode(.destinationOut)
        for marking in mascot.markings where marking.menuBar { fill(marking.shape, 0x000000, in: context) }
        for index in mascot.eyes.centres.indices {
            if awake {
                fill(mascot.eye(index), 0x000000, in: context)
            } else {
                context.addPath(mascot.lid(index))
                context.setLineWidth(mascot.lidWidth)
                context.setLineCap(.round)
                context.strokePath()
            }
        }
        context.setBlendMode(.normal)
        // Smaller than in colour, so there is still a ring of light round them at 16 points.
        guard awake else { return }
        for index in mascot.eyes.centres.indices { fill(mascot.pupil(index, size: 0.5), 0x000000, in: context) }
    }

    private func drawInColour(in context: CGContext) {
        fill(mascot.head, mascot.colors.body, to: mascot.colors.shade, in: context)
        context.saveGState()
        context.addPath(mascot.head)
        context.clip()
        // The softest shading would be a hard-edged blot here, and is too faint to miss.
        for marking in mascot.markings where marking.blur <= 8 {
            context.setAlpha(marking.opacity)
            fill(marking.shape, marking.color, to: marking.fade, in: context)
        }
        context.restoreGState()
        for index in mascot.eyes.centres.indices {
            fill(mascot.eye(index), mascot.colors.eyes, in: context)
            fill(mascot.pupil(index), mascot.colors.pupils, in: context)
            for glint in mascot.glints(index) { fill(glint, 0xffffff, in: context) }
        }
    }

    /// Fills `path`, fading down to `end` if there is one.
    private func fill(_ path: CGPath, _ hex: UInt32, to end: UInt32? = nil, in context: CGContext) {
        guard !path.isEmpty else { return }
        context.addPath(path)
        guard let end, let gradient = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
                                                 colors: [colour(hex), colour(end)] as CFArray, locations: nil) else {
            context.setFillColor(colour(hex))
            context.fillPath()
            return
        }
        let box = path.boundingBoxOfPath
        context.saveGState()
        context.clip()
        context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: box.minY), end: CGPoint(x: 0, y: box.maxY), options: [])
        context.restoreGState()
    }

    private func colour(_ hex: UInt32) -> CGColor {
        CGColor(srgbRed: CGFloat((hex >> 16) & 0xff) / 255, green: CGFloat((hex >> 8) & 0xff) / 255, blue: CGFloat(hex & 0xff) / 255, alpha: 1)
    }
}
