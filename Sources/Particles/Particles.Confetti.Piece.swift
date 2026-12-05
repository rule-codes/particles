import Numeric
public import Picture

extension Particles.Confetti {
    /// One scrap of confetti: how it flies, its size, its cut and its colour.
    public struct Piece: Sendable {
        public var flight: Particles.Flight
        public var width: Double
        public var height: Double
        public var cut: Particles.Card.Cut
        public var colour: Picture.Color

        public init(flight: Particles.Flight, width: Double, height: Double, cut: Particles.Card.Cut, colour: Picture.Color) {
            self.flight = flight
            self.width = width
            self.height = height
            self.cut = cut
            self.colour = colour
        }
    }
}

extension Particles.Confetti.Piece {
    /// A scrap thrown from a place at a velocity `launch` seconds after the confetti's start, its drag, its fall,
    /// its flutter, its size and its cut from fifteen draws and its colour one of `colours`: half are strips, three
    /// in ten squares and the rest discs. Nil for no colours, or a flight the draws do not give.
    public init?(from origin: Point<3, Double>, after launch: Double, velocity: Vector<3, Double>, colours: [Picture.Color], draws: Particles.Draws) {
        guard !colours.isEmpty else { return nil }
        let drag = 2.2 + 1.5 * draws[0]
        let falling = 170 + 150 * draws[1]
        let flutter = Particles.Flutter(
            spin: Angle.Radian.Value(2 * Double.pi * draws[2]),
            spinning: Angle.Radian.Value((draws[3] < 0.5 ? -1 : 1) * (0.8 + 3.5 * draws[4])),
            tumble: Angle.Radian.Value(2 * Double.pi * draws[5]),
            tumbling: Angle.Radian.Value((draws[6] < 0.5 ? -1 : 1) * (4 + 10 * draws[7])),
            sway: 8 + 26 * draws[8],
            swaying: Angle.Radian.Value(2 + 3 * draws[9]),
            phase: Angle.Radian.Value(2 * Double.pi * draws[10])
        )
        let flight: Particles.Flight
        do throws(Ballistics.Trajectory<Double>.Error) {
            flight = try Particles.Flight(
                from: origin,
                after: launch,
                velocity: velocity,
                acceleration: Vector(x: 0, y: -falling * drag, z: 0),
                drag: drag,
                flutter: flutter
            )
        } catch {
            return nil
        }
        let shape = draws[11]
        let (width, height, cut): (Double, Double, Particles.Card.Cut) =
            shape < 0.5
            ? (24 + 16 * draws[12], 7 + 4 * draws[13], .rectangle)
            : shape < 0.8 ? (14 + 7 * draws[12], 14 + 7 * draws[12], .rectangle) : (14 + 7 * draws[12], 14 + 7 * draws[12], .ellipse)
        self.init(flight: flight, width: width, height: height, cut: cut, colour: colours[Int(draws[14] * Double(colours.count)) % colours.count])
    }
}
