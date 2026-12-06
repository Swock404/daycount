import SwiftUI

struct ContentView: View {
    @StateObject private var store = EventStore()
    @State private var showingAdd = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.white.ignoresSafeArea()

                if store.items.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(store.items) { item in
                            EventRow(item: item)
                                .listRowBackground(Color.white)
                        }
                        .onDelete { store.delete(at: $0) }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("倒计时")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Color.limeDeep)
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddEventView { title, date in
                    store.add(EventItem(title: title, date: date))
                }
            }
        }
        .tint(Color.limeDeep)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar")
                .font(.system(size: 52))
                .foregroundStyle(Color.lime)
            Text("还没有倒计时")
                .font(.headline)
            Text("点右上角 + 新建一个")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

struct EventRow: View {
    let item: EventItem

    private var days: Int {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let target = cal.startOfDay(for: item.date)
        return cal.dateComponents([.day], from: today, to: target).day ?? 0
    }

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.headline)
                Text(item.date, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            trailing
        }
        .padding(.vertical, 8)
    }

    @ViewBuilder
    private var trailing: some View {
        if days == 0 {
            Text("今天")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(Color.limeDeep)
        } else {
            VStack(alignment: .trailing, spacing: 0) {
                Text("\(abs(days))")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.limeDeep)
                Text(days > 0 ? "天后" : "天前")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct AddEventView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var date = Date()

    let onSave: (String, Date) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("名称") {
                    TextField("比如：高考", text: $title)
                }
                Section("日期") {
                    DatePicker("目标日期",
                               selection: $date,
                               displayedComponents: .date)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.white)
            .navigationTitle("新建倒计时")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        onSave(t.isEmpty ? "未命名" : t, date)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
