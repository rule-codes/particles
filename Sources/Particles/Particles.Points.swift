public import Picture
public import Threefry
public import Vector

extension Particles {
    /// A finite set of places, each as likely as any other, such as points spread over the letters of a text.
    public struct Points: Sendable, Hashable {
        /// The places, at least one.
        public let places: [Point<3, Double>]

        /// The normal every home has, if any.
        public let normal: Vector<3, Double>?

        /// Points at places, nil for none.
        public init?(_ places: [Point<3, Double>], normal: Vector<3, Double>? = nil) {
            guard !places.isEmpty else { return nil }
            self.places = places
            self.normal = normal
        }
    }
}

extension Particles.Points {
    /// The letters of a text as points: of a lattice of square cells `spacing` wide over the text as swift-picture
    /// draws it, one corner of one cell at the left end of its first baseline, the point of every cell that a
    /// glyph's path holds under `nonzero`, glyph after glyph, each glyph's row by row from the top. A cell's
    /// point is its centre, or with a seed the place in it that `Threefry.Block.units(as:)` of the block at the
    /// cell's column and row gives. The points are laid in the world's plane z = 0 with picture y turned up and
    /// the middle of their box at the origin. The normal is +z. Nil when no cell's point lies inside a glyph.
    public init?(_ text: Typesetting.Text, spacing: Double, seed: Threefry.Key? = nil) {
        let points = text.glyphs.flatMap { glyph in
            Picture.Plane.Path(glyph.path).lattice(spacing: spacing, rule: .nonzero) { column, row in
                guard let seed else { return (0.5, 0.5) }
                let cell = Threefry.Block(UInt64(bitPattern: Int64(column)), UInt64(bitPattern: Int64(row)))
                let units = Threefry.block(key: seed, counter: cell).units(as: Double.self)
                return (units.first, units.second)
            }
        }
        let middle = Particles.middle(of: points)
        self.init(points.map { Particles.place(of: $0, around: middle) }, normal: Vector(x: 0, y: 0, z: 1))
    }
}

extension Particles.Points: Particles.Shape {
    /// A particle's home: draw 0 picks one of the places, each with an equal share.
    public func home(_ draws: Particles.Draws) -> Particles.Home {
        let index = Swift.min(Int(draws[0] * Double(places.count)), places.indices.last ?? 0)
        return Particles.Home(place: places[index], normal: normal)
    }
}
