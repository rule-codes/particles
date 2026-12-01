public import Picture
public import Picture_Coder

extension Particles.Cards: Picture.Coder.Drawing {
    public static var kind: Swift.String { "Particles.Cards" }

    /// The cards' rectangle and scale, and each card: its centre, its two half sides, its cut, its colour, its
    /// brightness, glint, shine, blur and distance.
    public func write(into writer: inout Picture.Coder.Writer) throws(Picture.Coder.Error) {
        writer.rectangle(frame)
        writer.double(scale)
        writer.count(Cardinal(UInt(cards.count)))
        for card in cards {
            writer.point(card.center)
            writer.vector(card.across)
            writer.vector(card.along)
            switch card.cut {
            case .rectangle: writer.tag(0)
            case .ellipse: writer.tag(1)
            }
            writer.color(card.color)
            writer.double(card.brightness)
            writer.double(card.glint)
            writer.color(card.shine)
            writer.double(card.blur)
            writer.double(card.distance)
        }
    }

    public init(from reader: inout Picture.Coder.Reader) throws(Picture.Coder.Error) {
        let frame = try reader.rectangle()
        self.init(frame: frame, scale: try reader.double())
        let count = Int(bitPattern: try reader.count(least: 113))
        for _ in 0..<count {
            let center = try reader.point()
            let across: Vector<2, Double> = try reader.vector()
            let along: Vector<2, Double> = try reader.vector()
            let cut: Particles.Card.Cut
            switch try reader.tag() {
            case 0: cut = .rectangle
            case 1: cut = .ellipse
            case let other: throw .unknown(case: other, of: "Particles.Card.Cut")
            }
            let color = try reader.color()
            let (brightness, glint) = (try reader.double(), try reader.double())
            let shine = try reader.color()
            let (blur, distance) = (try reader.double(), try reader.double())
            add(
                Particles.Card(
                    center: center,
                    across: across,
                    along: along,
                    cut: cut,
                    color: color,
                    brightness: brightness,
                    glint: glint,
                    shine: shine,
                    blur: blur,
                    distance: distance
                )
            )
        }
    }
}
