extension Particles.Formation {
    public struct Step: Sendable {
        public var form: any Particles.Form<Grain, Setting, Failure>
        public var passage: (@Sendable (Setting) -> Particles.Passage)?
        public var dimming: @Sendable (Grain, Double) -> Double
        public var sharp: Bool
        public var solid: Bool

        public init(
            _ form: some Particles.Form<Grain, Setting, Failure>,
            by passage: (@Sendable (Setting) -> Particles.Passage)? = nil,
            sharp: Bool = false,
            solid: Bool = false,
            dimming: @escaping @Sendable (Grain, Double) -> Double = { _, _ in 1 }
        ) {
            self.form = form
            self.passage = passage
            self.sharp = sharp
            self.solid = solid
            self.dimming = dimming
        }
    }
}
