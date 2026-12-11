//
//  PetSitterTests.swift
//  PetSitterTests
//

import Foundation
import PDFKit
import Testing
@testable import PetSitter

@MainActor
struct DataCompatibilityTests {
    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    private let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        return e
    }()

    @Test func olderDataWithMissingFieldsStillLoads() throws {
        // A minimal pet as an older (or future-trimmed) version might have saved it.
        let json = """
        [{ "id": "6F9619FF-8B86-D011-B42D-00C04FC964FF", "name": "Rex",
           "feeding": { "meals": [ { "time": { "hour": 7, "minute": 30 }, "label": "Breakfast" } ] } }]
        """
        let pets = try decoder.decode([Pet].self, from: Data(json.utf8))
        #expect(pets.count == 1)
        #expect(pets[0].name == "Rex")
        #expect(pets[0].species == .dog)
        #expect(pets[0].feeding.meals.first?.amount == "")
        #expect(pets[0].medications.isEmpty)
    }

    @Test func unknownEnumValuesFallBackInsteadOfFailing() throws {
        let json = """
        { "id": "6F9619FF-8B86-D011-B42D-00C04FC964FF", "name": "Kiwi", "species": "dragon", "theme": "neon" }
        """
        let pet = try decoder.decode(Pet.self, from: Data(json.utf8))
        #expect(pet.name == "Kiwi")
        #expect(pet.species == .dog)
        #expect(pet.theme == .sunset)
    }

    @Test func samplePetsRoundTrip() throws {
        let pets = SampleData.pets()
        let decoded = try decoder.decode([Pet].self, from: encoder.encode(pets))
        #expect(decoded.map(\.id) == pets.map(\.id))
        #expect(decoded.map(\.timeline.count) == pets.map(\.timeline.count))
        #expect(decoded[0].behavior == pets[0].behavior)
    }

    @Test func sessionsAndSettingsRoundTrip() throws {
        var session = SittingSession()
        session.title = "Cottage"
        session.options.includeHealth = false
        let decoded = try decoder.decode(SittingSession.self, from: encoder.encode(session))
        #expect(decoded.title == "Cottage")
        #expect(decoded.options.includeHealth == false)

        let settings = AppSettings(ownerName: "Sam", ownerPhone: "555", ownerEmail: "", appLockEnabled: true)
        #expect(try decoder.decode(AppSettings.self, from: encoder.encode(settings)) == settings)
    }
}

@MainActor
struct ScheduleTests {
    @Test func timelineIsChronologicalAndExpandsEachDose() {
        var pet = Pet()
        pet.feeding.meals = [Meal(time: TimeOfDay(hour: 18), label: "Dinner", amount: "1 cup")]
        pet.medications = [Medication(name: "Drops", times: [TimeOfDay(hour: 20), TimeOfDay(hour: 8)])]
        pet.routine = [RoutineItem(time: TimeOfDay(hour: 12), kind: .walk)]

        let times = pet.timeline.map(\.time.hour)
        #expect(times == [8, 12, 18, 20])
        #expect(pet.timeline.filter { $0.kind == .medication }.count == 2)
    }

    @Test func sessionStatusFollowsDates() {
        let today = Calendar.current.startOfDay(for: .now)
        var session = SittingSession()
        session.start = today
        session.end = today
        #expect(session.status == .active)

        session.start = Calendar.current.date(byAdding: .day, value: 3, to: today)!
        session.end = Calendar.current.date(byAdding: .day, value: 5, to: today)!
        #expect(session.status == .upcoming)
        #expect(session.nights == 2)
    }
}

@MainActor
struct ExportTests {
    @Test func passportPDFHasPagesForEveryPet() throws {
        let store = PetStore()
        let pets = SampleData.pets()
        var session = SittingSession()
        session.petIDs = pets.map(\.id)
        session.sitterName = "Emma"

        let result = ExportService.export(format: .passport, pets: pets, options: ShareOptions(), session: session, store: store)
        let url = try #require(result.urls.first)
        let document = try #require(PDFDocument(url: url))
        // Cover page + at least one page per pet.
        #expect(document.pageCount >= pets.count + 1)
        #expect(result.previews.count == document.pageCount)
    }

    @Test func careCardsAreOnePerPet() {
        let pets = SampleData.pets()
        let result = ExportService.export(format: .card, pets: pets, options: ShareOptions(), session: nil, store: PetStore())
        #expect(result.urls.count == pets.count)
        #expect(result.previews.allSatisfy { $0.size.width > 300 })
    }

    @Test func plainTextRespectsShareOptions() throws {
        let pets = SampleData.pets()
        var options = ShareOptions()
        options.includeMedication = false
        let text = try #require(ExportService.export(format: .text, pets: pets, options: options, session: nil, store: PetStore()).text)
        #expect(text.contains("CHARLIE"))
        #expect(text.contains("LUNA"))
        #expect(!text.contains("MEDICATION"))
    }
}

@MainActor
struct LocalizationTests {
    private var french: Bundle? {
        Bundle.main.path(forResource: "fr", ofType: "lproj").flatMap(Bundle.init(path:))
    }

    @Test func frenchTranslationsShipInTheApp() throws {
        let fr = try #require(french)
        #expect(fr.localizedString(forKey: "Care Passport", value: nil, table: nil) == "Passeport de soins")
        #expect(fr.localizedString(forKey: "My Pets", value: nil, table: nil) == "Mes animaux")
    }

    @Test func frenchPluralsUseTheRightForm() throws {
        let fr = try #require(french)
        let format = fr.localizedString(forKey: "%lld nights", value: nil, table: nil)
        let locale = Locale(identifier: "fr_CA")
        #expect(String(format: format, locale: locale, 1) == "1 nuit")
        #expect(String(format: format, locale: locale, 3) == "3 nuits")
    }
}
