import Foundation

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
            portionNotes: "Use the green scoop in the pantry. Add a splash of warm water.",
            meals: [
                Meal(time: TimeOfDay(hour: 7, minute: 30), label: "Breakfast", amount: "1 cup"),
                Meal(time: TimeOfDay(hour: 17, minute: 30), label: "Dinner", amount: "1 cup"),
            ],
            treats: "Max 3 dental chews a day. Carrots are fine.",
            forbiddenFoods: "Chicken, grapes, chocolate"
        )
        charlie.medications = [
            Medication(name: "Apoquel", dosage: "16 mg · 1 tablet", times: [TimeOfDay(hour: 8)],
                       instructions: "Hide it in a piece of cheese. He will try to spit it out!", withFood: true),
        ]
        charlie.routine = [
            RoutineItem(time: TimeOfDay(hour: 7), kind: .potty, title: "Morning bathroom break"),
            RoutineItem(time: TimeOfDay(hour: 12), kind: .walk, title: "Afternoon walk", notes: "30 min around the park. Harness, not collar."),
            RoutineItem(time: TimeOfDay(hour: 15), kind: .play, title: "Fetch in the yard", notes: "Blue ball only"),
            RoutineItem(time: TimeOfDay(hour: 22), kind: .potty, title: "Last bathroom break"),
            RoutineItem(time: TimeOfDay(hour: 22, minute: 30), kind: .bedtime, title: "Bedtime", notes: "Sleeps on his bed beside the couch"),
        ]
        charlie.health = Health(
            conditions: "Seasonal skin allergies",
            allergies: "Chicken",
            restrictions: "No jumping in the car — use the ramp",
            specialCare: "Wipe paws after walks"
        )
        charlie.behavior = Behavior(
            personality: "Very friendly and gentle. Loves everyone he meets.",
            fears: "Thunderstorms and fireworks — he hides in the bathroom.",
            favoriteThings: "His blue ball, belly rubs, the squeaky duck",
            commands: "Sit, down, paw, leave it, wait",
            goodWithKids: .yes, goodWithDogs: .yes, goodWithCats: .caution
        )
        charlie.contacts = [
            EmergencyContact(role: .vet, name: "Dr. Martin — Lakeside Animal Hospital", phone: "(514) 555-0142", address: "120 Lakeshore Rd"),
            EmergencyContact(role: .emergencyVet, name: "24/7 Pet Emergency Center", phone: "(514) 555-0199"),
        ]
        charlie.instructions = "During storms, close the blinds and turn on the TV. He calms down with the radio on."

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
            portionNotes: "She eats fast — use the slow-feeder bowl.",
            meals: [
                Meal(time: TimeOfDay(hour: 7, minute: 30), label: "Breakfast", amount: "1¼ cups"),
                Meal(time: TimeOfDay(hour: 12, minute: 30), label: "Lunch", amount: "½ cup"),
                Meal(time: TimeOfDay(hour: 17, minute: 30), label: "Dinner", amount: "1¼ cups"),
            ],
            treats: "Freeze-dried liver, 5 pieces max",
            forbiddenFoods: "Grapes, onions, chocolate"
        )
        luna.routine = [
            RoutineItem(time: TimeOfDay(hour: 6, minute: 45), kind: .wake, title: "Wake up"),
            RoutineItem(time: TimeOfDay(hour: 9), kind: .walk, title: "Morning run", notes: "She pulls — use the gentle leader"),
            RoutineItem(time: TimeOfDay(hour: 14), kind: .nap, title: "Crate nap"),
            RoutineItem(time: TimeOfDay(hour: 19), kind: .play, title: "Tug of war"),
            RoutineItem(time: TimeOfDay(hour: 22), kind: .bedtime, title: "Bedtime in crate"),
        ]
        luna.behavior = Behavior(
            personality: "Energetic, playful and a little stubborn.",
            fears: "The vacuum cleaner",
            favoriteThings: "Swimming, tug ropes, the rope toy",
            commands: "Sit, stay, come, drop it",
            goodWithKids: .yes, goodWithDogs: .yes, goodWithCats: .no
        )
        luna.contacts = [
            EmergencyContact(role: .vet, name: "Dr. Martin — Lakeside Animal Hospital", phone: "(514) 555-0142"),
        ]
        luna.instructions = "Never leave her alone in the yard — she can dig under the fence."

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
                Meal(time: TimeOfDay(hour: 8), label: "Breakfast", amount: "⅓ cup dry"),
                Meal(time: TimeOfDay(hour: 18), label: "Dinner", amount: "½ can wet food"),
            ],
            forbiddenFoods: "Milk, tuna in oil"
        )
        milo.medications = [
            Medication(name: "Thyroid drops", dosage: "0.5 ml", times: [TimeOfDay(hour: 8), TimeOfDay(hour: 20)],
                       instructions: "Mix into wet food.", withFood: true),
        ]
        milo.health = Health(conditions: "Hyperthyroidism", allergies: "", restrictions: "Indoor only", specialCare: "Brush every two days")
        milo.behavior = Behavior(personality: "Calm, affectionate, loves windows.", fears: "Strangers at first — give him time",
                                 favoriteThings: "Feather wand, sunny spots", goodWithKids: .caution, goodWithDogs: .caution, goodWithCats: .yes)
        milo.routine = [
            RoutineItem(time: TimeOfDay(hour: 20, minute: 30), kind: .grooming, title: "Brushing", notes: "Every other day"),
            RoutineItem(time: TimeOfDay(hour: 9), kind: .other, title: "Clean litter box"),
        ]

        return [charlie, luna, milo]
    }
}
