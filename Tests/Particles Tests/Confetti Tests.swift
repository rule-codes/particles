import Particles
import Testing

extension `Particles Tests` {
    @Suite
    struct `Confetti flies out of a burst and falls through the frame` {}
}

extension `Particles Tests`.`Confetti flies out of a burst and falls through the frame` {
    static let frame = `Particles Tests`.rectangle(0, 0, 1000, 600)
    static let view = Particles.View(
        camera: .perspective(distance: 1600, scale: 1, viewport: frame, near: 40, far: 20000, depth: .unit),
        viewport: frame
    )
    static let population = Particles.Population(seed: Threefry.Key(5, 1), count: 60)
    static let colours = [Picture.Color.white, .black]

    @Test
    func `A burst has a scrap for each particle and shows none before it starts`() {
        let burst = Particles.Confetti(pieces: Particles.Confetti.burst(from: Point(x: 0, y: 0, z: 0), Self.population, colours: Self.colours))
        #expect(burst.pieces.count == 60)
        #expect(burst.cards(after: 0, through: Self.view).isEmpty)
        #expect(!burst.cards(after: 0.2, through: Self.view).isEmpty)
        #expect(Particles.Confetti.burst(from: Point(x: 0, y: 0, z: 0), Self.population, colours: []).isEmpty)
    }

    @Test
    func `What drifts starts above the frame and comes into it`() {
        let drift = Particles.Confetti(pieces: Particles.Confetti.drift(over: 1000, 600, for: 1, Self.population, colours: Self.colours))
        #expect(drift.cards(after: 0.05, through: Self.view).count < drift.cards(after: 3, through: Self.view).count)
    }
}
