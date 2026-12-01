import Numeric
public import Picture

extension Particles {
    public struct Drift: Sendable, Hashable, Particles.Form {
        public typealias Grain = Particles.Draws
        public typealias Setting = Void
        public typealias Failure = Never

        public var population: Particles.Population
        public var box: Picture.Plane.Rectangle
        public var across: Spread
        public var down: Spread
        public var sway: Sway
        public var twinkle: Twinkle
        public var radius: Spread
        public var color: Picture.Color
        public var strength: Double

        public init(
            _ population: Particles.Population,
            in box: Picture.Plane.Rectangle,
            across: Spread,
            down: Spread,
            sway: Sway,
            twinkle: Twinkle,
            radius: Spread,
            color: Picture.Color,
            strength: Double = 1
        ) {
            self.population = population
            self.box = box
            self.across = across
            self.down = down
            self.sway = sway
            self.twinkle = twinkle
            self.radius = radius
            self.color = color
            self.strength = strength
        }

        public func cast(_ grains: [Particles.Draws], in setting: Void) -> Particles.Formation<Particles.Draws, Void, Never>.Cast {
            Particles.Formation<Particles.Draws, Void, Never>.Cast(order: { _ in 0 }) { clock in
                Particles.Formation<Particles.Draws, Void, Never>.Pose { draws in
                    Particles.Dot(mote: mote(of: draws, after: clock.seconds))
                }
            }
        }
    }
}

extension Particles.Drift {
    public var grains: [Particles.Draws] {
        population.particles.map { population.draws(of: $0) }
    }

    public func mote(of draws: Particles.Draws, after seconds: Double) -> Particles.Mote {
        let (left, top) = (box.llx.underlying, box.lly.underlying)
        let (width, height) = (box.urx.underlying - left, box.ury.underlying - top)
        let x = Self.wrapped(width * draws[0] + seconds * across.value(draws[1]), within: width)
        let y = Self.wrapped(height * draws[2] + seconds * down.value(draws[3]), within: height)
        let swayed = sway.reach * Double.sin(sway.rate * seconds + 2 * Double.pi * draws[6])
        let shine = twinkle.least + twinkle.depth * Double.sin(twinkle.rate * seconds + twinkle.phase * draws[4])
        return Particles.Mote(
            position: Picture.Plane.Point<2>([left + x + swayed, top + y]),
            radius: radius.value(draws[5]),
            color: color,
            strength: strength * shine
        )
    }

    public func motes(after seconds: Double) -> [Particles.Mote] {
        grains.map { mote(of: $0, after: seconds) }
    }

    public func motes(at instant: Rational) -> [Particles.Mote] {
        motes(after: instant.seconds)
    }

    static func wrapped(_ value: Double, within length: Double) -> Double {
        guard length > 0 else { return 0 }
        let rest = value.truncatingRemainder(dividingBy: length)
        return rest < 0 ? rest + length : rest
    }
}
