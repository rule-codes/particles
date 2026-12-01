extension Particles.Formation {
    public struct Pose: Sendable {
        public var view: Particles.View?
        public var dot: @Sendable (Grain) -> Particles.Dot

        public init(view: Particles.View? = nil, dot: @escaping @Sendable (Grain) -> Particles.Dot) {
            self.view = view
            self.dot = dot
        }
    }
}
