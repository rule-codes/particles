import Particles
import Testing

extension `Particles Tests` {
    @Suite
    struct `A drift carries motes through a box and wraps them in it` {}
}

extension `Particles Tests`.`A drift carries motes through a box and wraps them in it` {
    typealias Tests = `Particles Tests`

    static func drift(sway: Double = 6) -> Particles.Drift {
        Particles.Drift(
            Particles.Population(seed: Threefry.Key(5, 17), count: 20),
            in: Tests.rectangle(440, 200, 560, 640),
            across: .init(least: 7.2, spread: 18),
            down: .init(least: 0, spread: -9),
            sway: .init(reach: sway, rate: 1),
            twinkle: .init(least: 0.5, depth: 0.5, rate: 2.3, phase: 9),
            radius: .init(least: 2.2, spread: 2),
            color: .white,
            strength: 0.55
        )
    }

    @Test
    func `Every mote stays in its box, the same at the same time and moved at another`() {
        let drift = Self.drift(sway: 0)
        for seconds in [0.0, 3.5, 40.0, 1000.0] {
            let motes = drift.motes(after: seconds)
            #expect(motes.count == 20)
            #expect(motes.allSatisfy { $0.position[0] >= 440 && $0.position[0] <= 1000 && $0.position[1] >= 200 && $0.position[1] <= 840 })
            #expect(motes == drift.motes(after: seconds))
        }
        #expect(drift.motes(after: 1) != drift.motes(after: 2))
    }

    @Test
    func `A mote's size and light lie in the drift's ranges`() {
        for mote in Self.drift().motes(after: 7.25) {
            #expect(mote.radius >= 2.2 && mote.radius < 4.2)
            #expect(mote.strength >= 0 && mote.strength <= 0.55)
            #expect(mote.color == .white)
        }
    }

    @Test
    func `A drift is a formation of one step whose walk gives its motes`() {
        let drift = Self.drift()
        let walk = Particles.Formation<Particles.Draws, Void, Never>.Walk(
            Particles.Formation([.init(drift)], rate: .thirty),
            drift.grains,
            in: ()
        )
        let clock = walk.clock(Tests.seconds(2500))
        let poses = walk.poses(clock)
        let dots = walk.grains.indices.compactMap { walk.dot(Ordinal(UInt($0)), poses, clock)?.mote }
        #expect(dots == drift.motes(at: Tests.seconds(2500)))
    }
}
