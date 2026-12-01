import Picture
import Picture_Test_Support
import Testing
import Timeline

@testable import Particles

/// Each component drawn at a few moments in the in-memory fonts, held to a digest of the picture's canonical
/// bytes recorded from the drawing before the components were reworked: `Picture.digest` of Picture Test Support,
/// FNV-1a of `Picture.Coder`'s bytes.
@Suite struct `Fixture Tests` {

    static func pictures() throws -> [(Swift.String, Picture)] {
        var drawn: [(Swift.String, Picture)] = []
        let shockwave = Particles.Shockwave(
            at: Picture.Plane.Point<2>([300, 200]),
            style: .init(
                radius: 20,
                reach: 600,
                pen: 30,
                least: 4,
                color: .white,
                finish: Picture.Color(hex: 0xB9F8DA),
                fall: .power(2),
                trail: .init(count: 3, lag: 0.06, fade: 0.6),
                glow: .init(deviation: 12, strength: 1)
            )
        )
        drawn.append(("shockwave thrown", Picture(shockwave, at: .init(spread: 0))))
        drawn.append(("shockwave spreading", Picture(shockwave, at: .init(spread: 0.3))))
        drawn.append(("shockwave late", Picture(shockwave, at: .init(spread: 0.7))))

        let glint = Particles.Glint(
            over: Picture.Plane.Path(Picture.Plane.Rectangle(llx: 100, lly: 50, urx: 500, ury: 150)),
            style: .init(color: .white, strength: 0.85, width: 160, slant: 0.4, glow: .init(deviation: 10, strength: 0.8))
        )
        drawn.append(("glint middle", Picture(glint, at: .init(swept: 0.5))))
        drawn.append(("glint dim", Picture(glint, at: .init(swept: 0.3, light: 0.6))))

        let twinkle = Particles.Twinkle(
            at: Picture.Plane.Point<2>([200, 200]),
            style: .init(
                rays: [.init(angle: 0, length: 120, width: 3), .init(angle: Double.pi / 4, length: 38, width: 3)],
                color: .white,
                core: Picture.Color(hex: 0xFFC060),
                base: 4,
                radius: 50,
                turn: 0.6
            )
        )
        drawn.append(("twinkle whole", Picture(twinkle, at: .init(shone: 0.5))))
        drawn.append(("twinkle early", Picture(twinkle, at: .init(shone: 0.2))))

        return drawn
    }

    static let recorded: [Swift.String: UInt64] = [
        "shockwave thrown": 8_215_370_854_340_763_122,
        "shockwave spreading": 14_869_565_269_725_011_032,
        "shockwave late": 8_156_758_466_349_319_400,
        "glint middle": 3_544_492_648_961_484_773,
        "glint dim": 12_758_113_257_863_295_687,
        "twinkle whole": 16_052_266_237_348_569_002,
        "twinkle early": 14_362_424_290_408_024_042,
    ]

    @Test func `each component draws the picture recorded for it`() throws {
        for (name, picture) in try Self.pictures() {
            let digest = picture.digest
            #expect(digest != 0, "\(name) is written whole")
            #expect(Self.recorded[name] == digest, "\(name): \(digest)")
        }
    }
}
