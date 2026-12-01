public import Picture

extension Particles.Formation {
    public struct Cast: Sendable {
        public var pose: @Sendable (Particles.Clock) -> Pose
        public var order: @Sendable (Grain) -> Double
        public var behind: @Sendable (Particles.Clock) -> Picture
        public var over: @Sendable (Particles.Clock, Picture) -> Picture

        public init(
            order: @escaping @Sendable (Grain) -> Double,
            behind: @escaping @Sendable (Particles.Clock) -> Picture = { _ in [] },
            over: @escaping @Sendable (Particles.Clock, Picture) -> Picture = { $1 },
            pose: @escaping @Sendable (Particles.Clock) -> Pose
        ) {
            self.pose = pose
            self.order = order
            self.behind = behind
            self.over = over
        }
    }
}
