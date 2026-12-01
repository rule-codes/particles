extension Particles.Grain.Style {
    public struct Brightness: Sendable, Hashable {
        public var least: Double
        public var spread: Double

        public init(least: Double, spread: Double) {
            self.least = least
            self.spread = spread
        }
    }
}
