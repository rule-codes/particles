import Particles
import Testing

extension `Particles Tests` {
    @Suite
    struct `A formation walks grains from form to form` {}
}

extension `Particles Tests`.`A formation walks grains from form to form` {
    typealias Tests = `Particles Tests`
    typealias Formation = Particles.Formation<Int, Double, Never>

    struct Row: Particles.Form {
        typealias Grain = Int
        typealias Setting = Double
        typealias Failure = Never

        let height: Double

        func cast(_ grains: [Int], in setting: Double) -> Formation.Cast {
            let last = Double(Swift.max(grains.indices.last ?? 0, 1))
            return Formation.Cast(order: { Double($0) / last }) { _ in
                Formation.Pose { grain in
                    Particles.Dot(x: Double(grain) * setting, y: height, radius: 1, color: .white, strength: 1)
                }
            }
        }
    }

    static let passage = Particles.Passage(from: Tests.seconds(1000), to: Tests.seconds(3000), each: Tests.seconds(500))

    static let walk: Formation.Walk = {
        let formation = Formation(
            [
                Formation.Step(Row(height: 0)),
                Formation.Step(Row(height: 100), by: { _ in Self.passage }, dimming: { _, share in share }),
            ],
            rate: .thirty
        )
        return Formation.Walk(formation, Array(0..<5), in: 10)
    }()

    func dots(at thousandths: Int) -> [Particles.Dot] {
        let clock = Self.walk.clock(Tests.seconds(thousandths))
        let poses = Self.walk.poses(clock)
        return Self.walk.grains.indices.compactMap { Self.walk.dot(Ordinal(UInt($0)), poses, clock) }
    }

    @Test
    func `A clock reads its instant as frames at its rate and as seconds`() {
        let clock = Particles.Clock(Tests.seconds(1500), opened: Tests.seconds(1000), rate: .thirty)
        #expect(clock.position == 45)
        #expect(clock.opened == 30)
        #expect(clock.seconds == 1.5)
        #expect(Particles.Clock(Tests.seconds(1500), rate: .thirty).opened == 45)
        #expect(Self.walk.clock(Tests.seconds(1500)) == Particles.Clock(Tests.seconds(1500), rate: .thirty))
    }

    @Test
    func `Before the passage every grain is in the first form, after it in the last`() {
        let before = dots(at: 900)
        #expect(before.count == 5)
        #expect(before.allSatisfy { $0.mote.position[1] == 0 && $0.mote.strength == 1 })
        #expect(before.map { $0.mote.position[0] } == [0, 10, 20, 30, 40])
        let after = dots(at: 3000)
        #expect(after.allSatisfy { $0.mote.position[1] == 100 && $0.mote.strength == 1 })
    }

    @Test
    func `On its way a grain lies between the forms, dimmed by its step at its share`() {
        let share = Self.passage.share(of: 0.5, after: 2)
        #expect(share > 0 && share < 1)
        let dot = dots(at: 2000)[2]
        #expect(dot.mote.position[1] > 0 && dot.mote.position[1] < 100)
        #expect(abs(dot.mote.strength - share) < 1e-12)
        #expect(dots(at: 2000)[0].mote.position[1] == 100)
        #expect(dots(at: 2000)[4].mote.position[1] == 0)
    }

    @Test
    func `A formation of no steps sees nothing and adds no light`() {
        let empty = Formation.Walk(Formation([], rate: .thirty), Array(0..<3), in: 1)
        let clock = empty.clock(Tests.seconds(500))
        #expect(empty.dot(0, empty.poses(clock), clock) == nil)
        let light = empty.light(at: Tests.seconds(500), shutter: .closed, frame: Tests.rectangle(0, 0, 50, 120), persistence: 0, faintest: 0)
        #expect(light.sum == .zero)
    }

    @Test
    func `A walk's light holds every grain it sees`() {
        let light = Self.walk.light(at: Tests.seconds(3000), shutter: .closed, frame: Tests.rectangle(-5, -5, 60, 120), persistence: 0, faintest: 0)
        #expect(light.sum.w > 0)
        #expect(Self.walk.behind(Self.walk.clock(Tests.seconds(0))).elements.isEmpty)
    }
}

extension `Particles Tests` {
    @Suite
    struct `A grain draws its look from its style` {}
}

extension `Particles Tests`.`A grain draws its look from its style` {
    typealias Tests = `Particles Tests`

    static let style = Particles.Grain.Style(
        large: .init(share: 0.02, radius: 1.6, spread: 1.5),
        small: .init(radius: 0.5, spread: 1.0),
        brightness: .init(least: 0.45, spread: 0.55),
        tone: 0.5
    )

    @Test
    func `A grain's size, light and tone lie in its style's ranges, drawn from its own draws`() {
        (0..<200).forEach { number in
            let particle = Ordinal(UInt(number))
            let grain = Particles.Grain(particle, at: particle, of: Tests.population, style: Self.style)
            let look = Tests.population.draws(of: particle).stream(1)
            #expect(grain.index == particle)
            #expect(grain.draws == Tests.population.draws(of: particle))
            #expect(grain.radius == Self.style.radius(sort: look[0], size: look[1]))
            #expect(grain.radius >= 0.5 && grain.radius < 3.1)
            #expect(grain.brightness >= 0.45 && grain.brightness < 1)
            #expect(abs(grain.tone) <= 0.25)
            #expect(grain.hue >= 0 && grain.hue < 1000)
        }
    }

    @Test
    func `A large grain takes the large radius, a small one the square of its size`() {
        #expect(Self.style.radius(sort: 0.01, size: 0.5) == 1.6 + 1.5 * 0.5)
        #expect(Self.style.radius(sort: 0.5, size: 0.5) == 0.5 + 1.0 * 0.25)
    }
}
