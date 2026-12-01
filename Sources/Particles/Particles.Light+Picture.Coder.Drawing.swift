public import Picture
public import Picture_Coder

extension Particles.Light: Picture.Coder.Drawing {
    public static var kind: Swift.String { "Particles.Light" }

    /// The light's rectangle, scale and footprint, and what was added to it in order: a mote, a trail of motes
    /// with its persistence, or another light. Its width and height follow from the rest and are not written.
    public func write(into writer: inout Picture.Coder.Writer) throws(Picture.Coder.Error) {
        writer.rectangle(frame)
        writer.double(scale)
        writer.double(footprint)
        writer.count(Cardinal(UInt(additions.count)))
        for addition in additions {
            switch addition {
            case .mote(let mote):
                writer.tag(0)
                Self.write(mote, into: &writer)

            case .trail(let motes, let persistence):
                writer.tag(1)
                writer.count(Cardinal(UInt(motes.count)))
                for mote in motes { Self.write(mote, into: &writer) }
                writer.double(persistence)

            case .light(let other):
                writer.tag(2)
                try other.write(into: &writer)
            }
        }
    }

    public init(from reader: inout Picture.Coder.Reader) throws(Picture.Coder.Error) {
        let frame = try reader.rectangle()
        let scale = try reader.double()
        self.init(frame: frame, scale: scale, footprint: try reader.double())
        let count = Int(bitPattern: try reader.count())
        for _ in 0..<count {
            switch try reader.tag() {
            case 0:
                additions.append(.mote(try Self.mote(from: &reader)))

            case 1:
                let length = Int(bitPattern: try reader.count(least: 56))
                var motes: [Particles.Mote] = []
                for _ in 0..<length { motes.append(try Self.mote(from: &reader)) }
                additions.append(.trail(motes, persistence: try reader.double()))

            case 2:
                additions.append(.light(try Self(from: &reader)))

            case let other:
                throw .unknown(case: other, of: "Particles.Light.Addition")
            }
        }
    }

    /// A mote: its position, its radius, its colour, its strength and its blur.
    static func write(_ mote: Particles.Mote, into writer: inout Picture.Coder.Writer) {
        writer.point(mote.position)
        writer.double(mote.radius)
        writer.color(mote.color)
        writer.double(mote.strength)
        writer.double(mote.blur)
    }

    static func mote(from reader: inout Picture.Coder.Reader) throws(Picture.Coder.Error) -> Particles.Mote {
        let position = try reader.point()
        let radius = try reader.double()
        let color = try reader.color()
        let strength = try reader.double()
        return Particles.Mote(position: position, radius: radius, color: color, strength: strength, blur: try reader.double())
    }
}
