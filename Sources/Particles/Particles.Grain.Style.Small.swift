extension Particles.Grain.Style {
    public struct Small: Sendable, Hashable {
        public var radius: Double
        public var spread: Double

        public init(radius: Double, spread: Double) {
            self.radius = radius
            self.spread = spread
        }
    }
}
