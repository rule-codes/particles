extension Particles {
    public protocol Form<Grain, Setting, Failure>: Sendable {
        associatedtype Grain: Sendable
        associatedtype Setting: Sendable
        associatedtype Failure: Swift.Error

        func cast(_ grains: [Grain], in setting: Setting) throws(Failure) -> Particles.Formation<Grain, Setting, Failure>.Cast
    }
}
