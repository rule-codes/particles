public import Picture

extension Particles {
    public struct Grain: Sendable, Hashable {
        public var index: Ordinal
        public var draws: Particles.Draws
        public var radius: Double
        public var brightness: Double
        public var tone: Double
        public var phase: Double
        public var hue: Int

        public init(
            index: Ordinal,
            draws: Particles.Draws,
            radius: Double,
            brightness: Double,
            tone: Double,
            phase: Double,
            hue: some BinaryInteger
        ) {
            self.index = index
            self.draws = draws
            self.radius = radius
            self.brightness = brightness
            self.tone = tone
            self.phase = phase
            self.hue = Int(clamping: hue)
        }
    }
}

extension Particles.Grain {
    public init(_ particle: Ordinal, at index: Ordinal, of population: Particles.Population, style: Style) {
        let draws = population.draws(of: particle)
        let look = draws.stream(1)
        self.init(
            index: index,
            draws: draws,
            radius: style.radius(sort: look[0], size: look[1]),
            brightness: style.brightness.least + style.brightness.spread * look[2],
            tone: style.tone * (look[3] - 0.5),
            phase: 2 * Double.pi * look[4],
            hue: Int(look[5] * 1000)
        )
    }
}

extension Particles.Grain {
    @available(
        *,
        deprecated,
        message: "rewrite: init(index: Ordinal(UInt(clamping: $0)), draws: $1, radius: $2, brightness: $3, tone: $4, phase: $5, hue: $6)"
    )
    @_disfavoredOverload
    public init(
        index: some BinaryInteger,
        draws: Particles.Draws,
        radius: Double,
        brightness: Double,
        tone: Double,
        phase: Double,
        hue: some BinaryInteger
    ) {
        self.init(
            index: Ordinal(UInt(clamping: index)),
            draws: draws,
            radius: radius,
            brightness: brightness,
            tone: tone,
            phase: phase,
            hue: hue
        )
    }

    @available(*, deprecated, message: "rewrite: init($0, at: Ordinal(UInt(clamping: $1)), of: $2, style: $3)")
    @_disfavoredOverload
    public init(_ particle: Ordinal, at index: some BinaryInteger, of population: Particles.Population, style: Style) {
        self.init(particle, at: Ordinal(UInt(clamping: index)), of: population, style: style)
    }
}
