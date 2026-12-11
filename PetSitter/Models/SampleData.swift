import Foundation

// Debug builds only: used for App Store screenshots (`-demo`) and unit tests.
// Release builds ship without sample pets.
#if DEBUG

enum SampleData {
    static func pets() -> [Pet] {
        let calendar = Calendar.current
        func yearsAgo(_ y: Int, months: Int = 0) -> Date {
            calendar.date(byAdding: DateComponents(year: -y, month: -months), to: .now) ?? .now
        }

        var charlie = Pet()
        charlie.name = "Charlie"
        charlie.species = .dog
        charlie.breed = "Golden Retriever"
        charlie.birthday = yearsAgo(5, months: 3)
        charlie.weightKg = 32
        charlie.sex = .male
        charlie.microchip = "985 112 004 568 213"
        charlie.theme = .sunset
        charlie.feeding = Feeding(
            foodBrand: "Royal Canin Golden Retriever Adult",
            portionNotes: String(localized: "Use the green scoop in the pantry. Add a splash of warm water."),
            meals: [
                Meal(time: TimeOfDay(hour: 7, minute: 30), label: String(localized: "Breakfast"), amount: String(localized: "1 cup")),
                Meal(time: TimeOfDay(hour: 17, minute: 30), label: String(localized: "Dinner"), amount: String(localized: "1 cup")),
            ],
            treats: String(localized: "Max 3 dental chews a day. Carrots are fine."),
            forbiddenFoods: String(localized: "Chicken, grapes, chocolate")
        )
        charlie.medications = [
            Medication(name: "Apoquel", dosage: String(localized: "16 mg · 1 tablet"), times: [TimeOfDay(hour: 8)],
                       instructions: String(localized: "Hide it in a piece of cheese. He will try to spit it out!"), withFood: true),
        ]
        charlie.routine = [
            RoutineItem(time: TimeOfDay(hour: 7), kind: .potty, title: String(localized: "Morning bathroom break")),
            RoutineItem(time: TimeOfDay(hour: 12), kind: .walk, title: String(localized: "Afternoon walk"), notes: String(localized: "30 min around the park. Harness, not collar.")),
            RoutineItem(time: TimeOfDay(hour: 15), kind: .play, title: String(localized: "Fetch in the yard"), notes: String(localized: "Blue ball only")),
            RoutineItem(time: TimeOfDay(hour: 22), kind: .potty, title: String(localized: "Last bathroom break")),
            RoutineItem(time: TimeOfDay(hour: 22, minute: 30), kind: .bedtime, title: String(localized: "Bedtime"), notes: String(localized: "Sleeps on his bed beside the couch")),
        ]
        charlie.health = Health(
            conditions: String(localized: "Seasonal skin allergies"),
            allergies: String(localized: "Chicken"),
            restrictions: String(localized: "No jumping in the car — use the ramp"),
            specialCare: String(localized: "Wipe paws after walks")
        )
        charlie.behavior = Behavior(
            personality: String(localized: "Very friendly and gentle. Loves everyone he meets."),
            fears: String(localized: "Thunderstorms and fireworks — he hides in the bathroom."),
            favoriteThings: String(localized: "His blue ball, belly rubs, the squeaky duck"),
            commands: String(localized: "Sit, down, paw, leave it, wait"),
            goodWithKids: .yes, goodWithDogs: .yes, goodWithCats: .caution
        )
        charlie.contacts = [
            EmergencyContact(role: .vet, name: String(localized: "Dr. Martin — Lakeside Animal Hospital"), phone: "(514) 555-0142", address: "120 Lakeshore Rd"),
            EmergencyContact(role: .emergencyVet, name: String(localized: "24/7 Pet Emergency Center"), phone: "(514) 555-0199"),
        ]
        charlie.instructions = String(localized: "During storms, close the blinds and turn on the TV. He calms down with the radio on.")

        var luna = Pet()
        luna.name = "Luna"
        luna.species = .dog
        luna.breed = "Labrador"
        luna.birthday = yearsAgo(2, months: 7)
        luna.weightKg = 27.5
        luna.sex = .female
        luna.theme = .ocean
        luna.feeding = Feeding(
            foodBrand: "Acana Puppy & Junior",
            portionNotes: String(localized: "She eats fast — use the slow-feeder bowl."),
            meals: [
                Meal(time: TimeOfDay(hour: 7, minute: 30), label: String(localized: "Breakfast"), amount: String(localized: "1¼ cups")),
                Meal(time: TimeOfDay(hour: 12, minute: 30), label: String(localized: "Lunch"), amount: String(localized: "½ cup")),
                Meal(time: TimeOfDay(hour: 17, minute: 30), label: String(localized: "Dinner"), amount: String(localized: "1¼ cups")),
            ],
            treats: String(localized: "Freeze-dried liver, 5 pieces max"),
            forbiddenFoods: String(localized: "Grapes, onions, chocolate")
        )
        luna.routine = [
            RoutineItem(time: TimeOfDay(hour: 6, minute: 45), kind: .wake, title: String(localized: "Wake up")),
            RoutineItem(time: TimeOfDay(hour: 9), kind: .walk, title: String(localized: "Morning run"), notes: String(localized: "She pulls — use the gentle leader")),
            RoutineItem(time: TimeOfDay(hour: 14), kind: .nap, title: String(localized: "Crate nap")),
            RoutineItem(time: TimeOfDay(hour: 19), kind: .play, title: String(localized: "Tug of war")),
            RoutineItem(time: TimeOfDay(hour: 22), kind: .bedtime, title: String(localized: "Bedtime in crate")),
        ]
        luna.behavior = Behavior(
            personality: String(localized: "Energetic, playful and a little stubborn."),
            fears: String(localized: "The vacuum cleaner"),
            favoriteThings: String(localized: "Swimming, tug ropes, the rope toy"),
            commands: String(localized: "Sit, stay, come, drop it"),
            goodWithKids: .yes, goodWithDogs: .yes, goodWithCats: .no
        )
        luna.contacts = [
            EmergencyContact(role: .vet, name: String(localized: "Dr. Martin — Lakeside Animal Hospital"), phone: "(514) 555-0142"),
        ]
        luna.instructions = String(localized: "Never leave her alone in the yard — she can dig under the fence.")

        var milo = Pet()
        milo.name = "Milo"
        milo.species = .cat
        milo.breed = "Maine Coon"
        milo.birthday = yearsAgo(7)
        milo.weightKg = 6.8
        milo.sex = .male
        milo.theme = .lavender
        milo.feeding = Feeding(
            foodBrand: "Hill's Science Diet Indoor",
            meals: [
                Meal(time: TimeOfDay(hour: 8), label: String(localized: "Breakfast"), amount: String(localized: "⅓ cup dry")),
                Meal(time: TimeOfDay(hour: 18), label: String(localized: "Dinner"), amount: String(localized: "½ can wet food")),
            ],
            forbiddenFoods: String(localized: "Milk, tuna in oil")
        )
        milo.medications = [
            Medication(name: String(localized: "Thyroid drops"), dosage: String(localized: "0.5 ml"), times: [TimeOfDay(hour: 8), TimeOfDay(hour: 20)],
                       instructions: String(localized: "Mix into wet food."), withFood: true),
        ]
        milo.health = Health(conditions: String(localized: "Hyperthyroidism"), allergies: "", restrictions: String(localized: "Indoor only"), specialCare: String(localized: "Brush every two days"))
        milo.behavior = Behavior(personality: String(localized: "Calm, affectionate, loves windows."), fears: String(localized: "Strangers at first — give him time"),
                                 favoriteThings: String(localized: "Feather wand, sunny spots"), goodWithKids: .caution, goodWithDogs: .caution, goodWithCats: .yes)
        milo.routine = [
            RoutineItem(time: TimeOfDay(hour: 20, minute: 30), kind: .grooming, title: String(localized: "Brushing"), notes: String(localized: "Every other day")),
            RoutineItem(time: TimeOfDay(hour: 9), kind: .other, title: String(localized: "Clean litter box")),
        ]

        return [charlie, luna, milo]
    }
}
#endif
