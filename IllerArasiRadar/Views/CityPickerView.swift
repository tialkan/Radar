import SwiftUI

struct CityPickerView: View {
    let title: String
    let iconColor: Color
    @Binding var selectedCity: City?
    @Binding var selectedDistrict: District?
    let cities: [City]
    let districts: [District]
    let onCityChanged: (City?) -> Void
    
    @State private var citySearch = ""
    @State private var districtSearch = ""
    @State private var showCitySheet = false
    @State private var showDistrictSheet = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Başlık
            HStack(spacing: 7) {
                Circle()
                    .fill(iconColor)
                    .frame(width: 7, height: 7)
                
                Text(title)
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(.secondary)
                    .kerning(1.5)
                
                Spacer()
                
                if selectedCity != nil {
                    Button {
                        withAnimation(.easeOut(duration: 0.2)) {
                            selectedCity = nil
                            selectedDistrict = nil
                            onCityChanged(nil)
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(.tertiary)
                            .frame(width: 20, height: 20)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 8)
            
            // İl
            Button { showCitySheet = true } label: {
                pickerRow(
                    text: selectedCity?.Name ?? "İl seçin",
                    isSelected: selectedCity != nil,
                    showDivider: true
                )
            }
            
            // İlçe
            Button {
                guard selectedCity != nil else { return }
                showDistrictSheet = true
            } label: {
                pickerRow(
                    text: selectedDistrict?.Name ?? (selectedCity != nil ? "İlçe seçin" : "—"),
                    isSelected: selectedDistrict != nil,
                    showDivider: false,
                    isDisabled: selectedCity == nil
                )
            }
            .disabled(selectedCity == nil)
        }
        .glassCard(cornerRadius: 16, opacity: 0.1)
        
        .sheet(isPresented: $showCitySheet) {
            pickerSheet(
                title: "İl Seçin",
                search: $citySearch,
                items: filteredCities,
                selectedId: selectedCity?.Id
            ) { city in
                selectedCity = city
                selectedDistrict = nil
                onCityChanged(city)
                showCitySheet = false
                citySearch = ""
            } dismiss: {
                showCitySheet = false
                citySearch = ""
            }
        }
        
        .sheet(isPresented: $showDistrictSheet) {
            pickerSheet(
                title: selectedCity?.Name ?? "İlçe",
                search: $districtSearch,
                items: filteredDistricts,
                selectedId: selectedDistrict?.Id
            ) { district in
                selectedDistrict = district
                showDistrictSheet = false
                districtSearch = ""
            } dismiss: {
                showDistrictSheet = false
                districtSearch = ""
            }
        }
    }
    
    // MARK: - Row
    private func pickerRow(text: String, isSelected: Bool, showDivider: Bool, isDisabled: Bool = false) -> some View {
        VStack(spacing: 0) {
            if showDivider {
                Divider().padding(.horizontal, 16).opacity(0.5)
            }
            HStack {
                Text(text)
                    .font(.system(size: 15, weight: isSelected ? .medium : .regular))
                    .foregroundStyle(isSelected ? .primary : (isDisabled ? .quaternary : .secondary))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.quaternary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            
            if showDivider {
                Divider().padding(.horizontal, 16).opacity(0.5)
            }
        }
    }
    
    // MARK: - Sheet
    private func pickerSheet<Item: Identifiable & Hashable>(
        title: String,
        search: Binding<String>,
        items: [Item],
        selectedId: Int?,
        onSelect: @escaping (Item) -> Void,
        dismiss: @escaping () -> Void
    ) -> some View where Item.ID == Int {
        NavigationStack {
            List(items) { item in
                Button {
                    HapticManager.impact(.light)
                    onSelect(item)
                } label: {
                    HStack {
                        Text(itemName(item))
                            .font(.system(size: 15))
                            .foregroundStyle(.primary)
                        Spacer()
                        if selectedId == item.id {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(AppTheme.navyLight)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .searchable(text: search, prompt: "Ara...")
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Kapat") { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
    
    // MARK: - Helpers
    private var filteredCities: [City] {
        citySearch.isEmpty ? cities : cities.filter { $0.Name.localizedCaseInsensitiveContains(citySearch) }
    }
    
    private var filteredDistricts: [District] {
        districtSearch.isEmpty ? districts : districts.filter { $0.Name.localizedCaseInsensitiveContains(districtSearch) }
    }
    
    private func itemName<T>(_ item: T) -> String {
        if let c = item as? City { return c.Name }
        if let d = item as? District { return d.Name }
        return ""
    }
}
