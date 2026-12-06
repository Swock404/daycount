import SwiftUI

struct EventItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var date: Date
}

final class EventStore: ObservableObject {
    @Published private(set) var items: [EventItem] = []

    private let key = "events_v1"

    init() {
        load()
    }

    func add(_ item: EventItem) {
        items.append(item)
        save()
    }

    func delete(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
        save()
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(items) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([EventItem].self, from: data)
        else { return }
        items = decoded
    }
}
