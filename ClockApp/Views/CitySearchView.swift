import SwiftUI

struct CitySearchView: View {
    var selectedID: String?
    var onSelect: (City) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    var body: some View {
        let groups = CityCatalog.grouped(CityCatalog.search(query))
        List {
            if groups.isEmpty {
                ContentUnavailableView.search(text: query)
            } else {
                ForEach(groups, id: \.region) { group in
                    Section(group.region.rawValue) {
                        ForEach(group.cities) { city in
                            Button {
                                onSelect(city)
                                dismiss()
                            } label: {
                                HStack(alignment: .firstTextBaseline, spacing: 12) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(city.name)
                                            .font(.system(size: 17, weight: .medium))
                                        Text(city.detail())
                                            .font(.system(size: 13))
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer(minLength: 8)
                                    if city.id == selectedID {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundStyle(.primary)
                                    }
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("\(city.name), \(city.detail())")
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .searchable(text: $query, prompt: "City or country")
        .navigationTitle("Cities")
        .navigationBarTitleDisplayMode(.inline)
    }
}
