import SwiftUI
import UniformTypeIdentifiers

struct OutfitBuilderView: View {

    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    // Input from select mode
    let initialSelectedIDs: Set<UUID>
    let onSave: (Outfit) -> Void

    // Outfit meta
    @State private var outfitName: String = ""
    @State private var scheduleEnabled: Bool = false
    @State private var plannedDate: Date = Date()

    // Ordered canvas items
    @State private var selectedOrdered: [UUID] = []

    // Filtering
    @State private var searchText: String = ""
    @State private var selectedCategory: Garment.Category? = nil

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                let isWide = geo.size.width >= 700

                Group {
                    if isWide {
                        HStack(spacing: 16) {
                            closetPane
                                .frame(maxWidth: .infinity)

                            canvasPane
                                .frame(width: min(420, geo.size.width * 0.42))
                        }
                        .padding(16)
                    } else {
                        ScrollView {
                            VStack(spacing: 16) {
                                closetPane
                                canvasPane
                            }
                            .padding(16)
                        }
                    }
                }
                .background(Color(.systemGroupedBackground))
            }
            .navigationTitle("Build Outfit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveOutfit() }
                        .disabled(selectedOrdered.isEmpty)
                }
            }
            .onAppear {
                selectedOrdered = Array(initialSelectedIDs)
            }
        }
    }

    // MARK: - Closet Pane

    private var filteredGarments: [Garment] {
        var result = store.garments

        if let selectedCategory {
            result = result.filter { $0.category == selectedCategory }
        }

        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !q.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(q)
                || ($0.color?.localizedCaseInsensitiveContains(q) ?? false)
            }
        }

        return result
    }

    private var closetPane: some View {
        VStack(alignment: .leading, spacing: 12) {

            // Outfit Meta
            VStack(alignment: .leading, spacing: 10) {

                TextField("Outfit name (optional)", text: $outfitName)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                Toggle("Schedule now", isOn: $scheduleEnabled)
                    .font(.system(size: 14, weight: .semibold))

                if scheduleEnabled {
                    DatePicker("Date", selection: $plannedDate, displayedComponents: [.date])
                        .datePickerStyle(.compact)
                }
            }
            .padding(14)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 18))

            // Search
            TextField("Search…", text: $searchText)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))

            // Category Chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {

                    FilterChip(title: "All", isSelected: selectedCategory == nil) {
                        withAnimation(.snappy) { selectedCategory = nil }
                    }

                    ForEach(Garment.Category.allCases) { cat in
                        FilterChip(title: cat.rawValue, isSelected: selectedCategory == cat) {
                            withAnimation(.snappy) {
                                selectedCategory = (selectedCategory == cat) ? nil : cat
                            }
                        }
                    }
                }
                .padding(.vertical, 2)
            }

            // Closet Grid
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 16)], spacing: 16) {
                ForEach(filteredGarments) { garment in
                    let isSelected = selectedOrdered.contains(garment.id)

                    GarmentCardView(garment: garment, isSelected: isSelected)
                        .onTapGesture {
                            toggle(garment.id)
                        }
                        .onDrag {
                            NSItemProvider(object: garment.id.uuidString as NSString)
                        }
                }
            }
        }
    }

    // MARK: - Canvas Pane

    private var canvasPane: some View {
        VStack(alignment: .leading, spacing: 12) {

            HStack {
                Text("Outfit Canvas")
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
                Text("\(selectedOrdered.count) item(s)")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
            }

            ZStack {
                RoundedRectangle(cornerRadius: 22)
                    .fill(.ultraThinMaterial)

                RoundedRectangle(cornerRadius: 22)
                    .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)

                if selectedOrdered.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "hand.draw")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(.secondary)

                        Text("Drag items here")
                            .font(.system(size: 15, weight: .semibold)

                        )

                        Text("Or tap items in your closet to add them.")
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 16)
                    }
                } else {
                    VStack(spacing: 12) {
                        ForEach(selectedOrdered, id: \.self) { id in
                            if let g = store.garments.first(where: { $0.id == id }) {
                                canvasRow(for: g)
                            }
                        }
                    }
                    .padding(14)
                }
            }
            .frame(minHeight: 280)
            .onDrop(of: [UTType.text], isTargeted: nil) { providers in
                handleDrop(providers: providers)
            }

            if !selectedOrdered.isEmpty {
                Button(role: .destructive) {
                    selectedOrdered.removeAll()
                } label: {
                    Text("Clear Canvas")
                        .font(.system(size: 14, weight: .semibold))
                }
                .padding(.top, 2)
            }
        }
        .padding(14)
        .background(Color(.systemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private func canvasRow(for garment: Garment) -> some View {
        HStack(spacing: 12) {

            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(.systemGray6))
                    .opacity(0.75)

                if let file = garment.imageFilename,
                   let img = ImageStore.load(file) {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFit()
                        .padding(10)
                } else {
                    Image(systemName: "tshirt")
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 80, height: 80)
            .clipShape(RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 2) {
                Text(garment.name)
                    .font(.system(size: 15, weight: .semibold))
                    .lineLimit(1)

                Text(garment.category.rawValue)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                selectedOrdered.removeAll { $0 == garment.id }
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(10)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    // MARK: - Actions

    private func toggle(_ id: UUID) {
        if selectedOrdered.contains(id) {
            selectedOrdered.removeAll { $0 == id }
        } else {
            selectedOrdered.append(id)
        }
    }

    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }

        provider.loadItem(forTypeIdentifier: UTType.text.identifier, options: nil) { item, _ in
            var str: String?

            if let data = item as? Data {
                str = String(data: data, encoding: .utf8)
            } else if let s = item as? String {
                str = s
            }

            guard let uuidString = str?.trimmingCharacters(in: .whitespacesAndNewlines),
                  let id = UUID(uuidString: uuidString) else { return }

            DispatchQueue.main.async {
                if !selectedOrdered.contains(id) {
                    selectedOrdered.append(id)
                }
            }
        }

        return true
    }

    private func saveOutfit() {

        let trimmed = outfitName.trimmingCharacters(in: .whitespacesAndNewlines)

        let name: String
        if trimmed.isEmpty {
            let tempOutfit = Outfit(
                name: "",
                garmentIDs: selectedOrdered
            )
            name = OutfitNamingEngine.generateName(
                for: tempOutfit,
                garments: store.garments
            )
        } else {
            name = trimmed
        }

        let outfit = Outfit(
            name: name,
            garmentIDs: selectedOrdered,
            plannedDate: scheduleEnabled ? plannedDate : nil
        )

        onSave(outfit)
        dismiss()
    }
}
