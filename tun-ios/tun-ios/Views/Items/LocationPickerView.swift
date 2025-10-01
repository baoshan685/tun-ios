//
//  LocationPickerView.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import SwiftUI
import Combine

struct LocationPickerView: View {
    @Binding var selectedLocation: Location?
    @Binding var selectedSubLocation: SubLocation?
    @Environment(\.presentationMode) var presentationMode
    
    @StateObject private var locationViewModel = LocationViewModel()
    @State private var showingAddLocation = false
    @State private var showingAddSubLocation = false
    @State private var searchText = ""
    
    var filteredLocations: [Location] {
        if searchText.isEmpty {
            return locationViewModel.locations
        } else {
            return locationViewModel.locations.filter { location in
                location.name.localizedCaseInsensitiveContains(searchText) ||
                location.subLocations?.contains { $0.name.localizedCaseInsensitiveContains(searchText) } == true
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                searchBar
                
                if locationViewModel.isLoading {
                    // Loading View
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.2)
                        Text("加载位置信息...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if filteredLocations.isEmpty {
                    // Empty State
                    emptyStateView
                } else {
                    // Location List
                    locationListView
                }
            }
            .navigationTitle("选择位置")
            .navigationBarItems(
                leading: Button("取消") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("完成") {
                    presentationMode.wrappedValue.dismiss()
                }
                .disabled(selectedLocation == nil)
            )
        }
        .onAppear {
            locationViewModel.loadLocations()
        }
        .alert("加载失败", isPresented: .constant(locationViewModel.errorMessage != nil)) {
            Button("确定") {
                locationViewModel.clearError()
            }
        } message: {
            if let errorMessage = locationViewModel.errorMessage {
                Text(errorMessage)
            }
        }
        .sheet(isPresented: $showingAddLocation) {
            AddLocationView()
                .environmentObject(locationViewModel)
        }
        .sheet(isPresented: $showingAddSubLocation) {
            if let location = selectedLocation {
                AddSubLocationView(location: location)
                    .environmentObject(locationViewModel)
            }
        }
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("搜索位置", text: $searchText)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !searchText.isEmpty {
                Button(action: {
                    searchText = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
    
    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "location")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            VStack(spacing: 8) {
                Text(searchText.isEmpty ? "暂无位置" : "未找到匹配的位置")
                    .font(.title3)
                    .fontWeight(.medium)
                
                Text(searchText.isEmpty ? "添加第一个位置来开始管理物品" : "尝试其他搜索关键词")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            if searchText.isEmpty {
                Button("添加位置") {
                    showingAddLocation = true
                }
                .buttonStyle(PrimaryButtonStyle())
                .frame(maxWidth: 200)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 40)
    }
    
    // MARK: - Location List View
    private var locationListView: some View {
        List {
            ForEach(filteredLocations) { location in
                LocationRowView(
                    location: location,
                    selectedLocation: $selectedLocation,
                    selectedSubLocation: $selectedSubLocation,
                    onAddSubLocation: {
                        selectedLocation = location
                        showingAddSubLocation = true
                    }
                )
            }
            
            // Add Location Button
            Button(action: {
                showingAddLocation = true
            }) {
                HStack {
                    Image(systemName: "plus.circle")
                        .foregroundColor(.blue)
                    Text("添加新位置")
                        .foregroundColor(.blue)
                    Spacer()
                }
                .padding(.vertical, 8)
            }
        }
        .listStyle(PlainListStyle())
    }
}

// MARK: - Location Row View
struct LocationRowView: View {
    let location: Location
    @Binding var selectedLocation: Location?
    @Binding var selectedSubLocation: SubLocation?
    let onAddSubLocation: () -> Void
    
    @State private var isExpanded = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Main Location Row
            Button(action: {
                if selectedLocation?.id == location.id {
                    selectedLocation = nil
                    selectedSubLocation = nil
                } else {
                    selectedLocation = location
                    selectedSubLocation = nil
                }
                withAnimation(.easeInOut(duration: 0.3)) {
                    isExpanded.toggle()
                }
            }) {
                HStack {
                    // Location Icon
                    Image(systemName: location.icon ?? "location")
                        .font(.title3)
                        .foregroundColor(.blue)
                        .frame(width: 24)
                    
                    // Location Info
                    VStack(alignment: .leading, spacing: 2) {
                        Text(location.name)
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        if let description = location.description {
                            Text(description)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    // Selection Indicator
                    if selectedLocation?.id == location.id {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.blue)
                    } else {
                        Image(systemName: "circle")
                            .foregroundColor(.gray)
                    }
                    
                    // Expand/Collapse Indicator
                    if !(location.subLocations?.isEmpty ?? true) {
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                .padding(.vertical, 12)
                .contentShape(Rectangle())
            }
            .buttonStyle(PlainButtonStyle())
            
            // Sub-locations
            if isExpanded && !(location.subLocations?.isEmpty ?? true) {
                VStack(spacing: 0) {
                    ForEach(location.subLocations ?? []) { subLocation in
                        SubLocationRowView(
                            subLocation: subLocation,
                            selectedSubLocation: $selectedSubLocation,
                            isParentSelected: selectedLocation?.id == location.id
                        )
                    }
                    
                    // Add Sub-location Button
                    Button(action: onAddSubLocation) {
                        HStack {
                            Image(systemName: "plus.circle")
                                .font(.caption)
                                .foregroundColor(.blue)
                            Text("添加子位置")
                                .font(.caption)
                                .foregroundColor(.blue)
                            Spacer()
                        }
                        .padding(.leading, 40)
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .background(Color(.systemGray6).opacity(0.5))
            }
        }
        .onAppear {
            isExpanded = selectedLocation?.id == location.id
        }
        .onChange(of: selectedLocation, initial: false) { _, newLocation in
            if newLocation?.id != location.id {
                isExpanded = false
            } else {
                isExpanded = true
            }
        }
    }
}

// MARK: - Sub-location Row View
struct SubLocationRowView: View {
    let subLocation: SubLocation
    @Binding var selectedSubLocation: SubLocation?
    let isParentSelected: Bool
    
    var body: some View {
        Button(action: {
            if selectedSubLocation?.id == subLocation.id {
                selectedSubLocation = nil
            } else {
                selectedSubLocation = subLocation
            }
        }) {
            HStack {
                // Indentation
                Rectangle()
                    .fill(Color.clear)
                    .frame(width: 40)
                
                // Sub-location Icon
                Image(systemName: subLocation.icon ?? "folder")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(width: 20)
                
                // Sub-location Info
                VStack(alignment: .leading, spacing: 2) {
                    Text(subLocation.name)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                    
                    if let description = subLocation.description {
                        Text(description)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                // Selection Indicator
                if selectedSubLocation?.id == subLocation.id {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                } else {
                    Image(systemName: "circle")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
            }
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(!isParentSelected)
        .opacity(isParentSelected ? 1.0 : 0.6)
    }
}

// MARK: - Add Location View
struct AddLocationView: View {
    @EnvironmentObject var locationViewModel: LocationViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var name = ""
    @State private var description = ""
    @State private var selectedIcon = "location"
    @State private var showingValidationAlert = false
    @State private var validationMessage = ""
    
    private let availableIcons = [
        "location", "house", "building", "car", "bag", "briefcase",
        "cabinet", "refrigerator", "bed.double", "sofa", "desk", "chair"
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Icon Selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("图标")
                            .font(.headline)
                            .fontWeight(.medium)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
                            ForEach(availableIcons, id: \.self) { icon in
                                Button(action: {
                                    selectedIcon = icon
                                }) {
                                    Image(systemName: icon)
                                        .font(.title2)
                                        .foregroundColor(selectedIcon == icon ? .white : .blue)
                                        .frame(width: 44, height: 44)
                                        .background(selectedIcon == icon ? Color.blue : Color(.systemGray6))
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                    
                    // Name Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("位置名称 *")
                            .font(.headline)
                            .fontWeight(.medium)
                        
                        TextField("请输入位置名称", text: $name)
                            .textFieldStyle(CustomTextFieldStyle())
                    }
                    
                    // Description Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("描述")
                            .font(.headline)
                            .fontWeight(.medium)
                        
                        TextField("请输入位置描述", text: $description, axis: .vertical)
                            .textFieldStyle(CustomTextFieldStyle())
                            .lineLimit(3...5)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 20)
            }
            .navigationTitle("添加位置")
            .navigationBarItems(
                leading: Button("取消") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("保存") {
                    saveLocation()
                }
                .disabled(!isFormValid)
            )
        }
        .alert("验证失败", isPresented: $showingValidationAlert) {
            Button("确定") {}
        } message: {
            Text(validationMessage)
        }
        .alert("保存失败", isPresented: .constant(locationViewModel.errorMessage != nil)) {
            Button("确定") {
                locationViewModel.clearError()
            }
        } message: {
            if let errorMessage = locationViewModel.errorMessage {
                Text(errorMessage)
            }
        }
        .onChange(of: locationViewModel.isLocationSaved, initial: false) { _, isSaved in
            if isSaved {
                presentationMode.wrappedValue.dismiss()
            }
        }
        .loadingOverlay(isLoading: locationViewModel.isLoading, message: "保存中...")
    }
    
    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private func saveLocation() {
        guard isFormValid else {
            validationMessage = "请填写位置名称"
            showingValidationAlert = true
            return
        }
        
        let createRequest = CreateLocationRequest(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            description: description.isEmpty ? nil : description,
            icon: selectedIcon,
            color: "#007AFF", // 默认蓝色
            isDefault: false, // 默认不是默认位置
            sortOrder: 0 // 默认排序
        )
        
        locationViewModel.createLocation(createRequest)
    }
}

// MARK: - Add Sub-location View
struct AddSubLocationView: View {
    let location: Location
    @EnvironmentObject var locationViewModel: LocationViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var name = ""
    @State private var description = ""
    @State private var selectedIcon = "folder"
    @State private var showingValidationAlert = false
    @State private var validationMessage = ""
    
    private let availableIcons = [
        "folder", "tray", "archivebox", "shippingbox", "cube.box",
        "cabinet", "refrigerator", "oven", "washer", "bed.double"
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Parent Location Info
                    VStack(alignment: .leading, spacing: 8) {
                        Text("父位置")
                            .font(.headline)
                            .fontWeight(.medium)
                        
                        HStack {
                            Image(systemName: location.icon ?? "location")
                                .foregroundColor(.blue)
                            Text(location.name)
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                    
                    // Icon Selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("图标")
                            .font(.headline)
                            .fontWeight(.medium)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
                            ForEach(availableIcons, id: \.self) { icon in
                                Button(action: {
                                    selectedIcon = icon
                                }) {
                                    Image(systemName: icon)
                                        .font(.title2)
                                        .foregroundColor(selectedIcon == icon ? .white : .blue)
                                        .frame(width: 44, height: 44)
                                        .background(selectedIcon == icon ? Color.blue : Color(.systemGray6))
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                    
                    // Name Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("子位置名称 *")
                            .font(.headline)
                            .fontWeight(.medium)
                        
                        TextField("请输入子位置名称", text: $name)
                            .textFieldStyle(CustomTextFieldStyle())
                    }
                    
                    // Description Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("描述")
                            .font(.headline)
                            .fontWeight(.medium)
                        
                        TextField("请输入子位置描述", text: $description, axis: .vertical)
                            .textFieldStyle(CustomTextFieldStyle())
                            .lineLimit(3...5)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 20)
            }
            .navigationTitle("添加子位置")
            .navigationBarItems(
                leading: Button("取消") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("保存") {
                    saveSubLocation()
                }
                .disabled(!isFormValid)
            )
        }
        .alert("验证失败", isPresented: $showingValidationAlert) {
            Button("确定") {}
        } message: {
            Text(validationMessage)
        }
        .alert("保存失败", isPresented: .constant(locationViewModel.errorMessage != nil)) {
            Button("确定") {
                locationViewModel.clearError()
            }
        } message: {
            if let errorMessage = locationViewModel.errorMessage {
                Text(errorMessage)
            }
        }
        .onChange(of: locationViewModel.isSubLocationSaved, initial: false) { _, isSaved in
            if isSaved {
                presentationMode.wrappedValue.dismiss()
            }
        }
        .loadingOverlay(isLoading: locationViewModel.isLoading, message: "保存中...")
    }
    
    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private func saveSubLocation() {
        guard isFormValid else {
            validationMessage = "请填写子位置名称"
            showingValidationAlert = true
            return
        }
        
        let createRequest = CreateSubLocationRequest(
            locationId: location.id,
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            description: description.isEmpty ? nil : description,
            icon: selectedIcon,
            color: "#007AFF", // 默认蓝色
            sortOrder: 0 // 默认排序
        )
        
        locationViewModel.createSubLocation(createRequest)
    }
}

// MARK: - Location ViewModel
class LocationViewModel: ObservableObject {
    @Published var locations: [Location] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isLocationSaved = false
    @Published var isSubLocationSaved = false
    
    private let apiService = APIService.shared
    
    func loadLocations() {
        isLoading = true
        errorMessage = nil
        
        apiService.getLocations()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] response in
                    self?.locations = response
                }
            )
            .store(in: &cancellables)
    }
    
    func createLocation(_ request: CreateLocationRequest) {
        isLoading = true
        errorMessage = nil
        isLocationSaved = false
        
        apiService.createLocation(request)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] response in
                    self?.locations.append(response)
                    self?.isLocationSaved = true
                }
            )
            .store(in: &cancellables)
    }
    
    func createSubLocation(_ request: CreateSubLocationRequest) {
        isLoading = true
        errorMessage = nil
        isSubLocationSaved = false
        
        apiService.createSubLocation(request)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] response in
                    // Update the parent location with new sub-location
                    if let locationIndex = self?.locations.firstIndex(where: { $0.id == request.locationId }),
                       let currentLocation = self?.locations[locationIndex] {
                        var updatedSubLocations = currentLocation.subLocations ?? []
                        updatedSubLocations.append(response)
                        // TODO: 需要重新加载位置列表或实现位置更新逻辑
                        self?.loadLocations()
                    }
                    self?.isSubLocationSaved = true
                }
            )
            .store(in: &cancellables)
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    private var cancellables = Set<AnyCancellable>()
}

// MARK: - Preview
struct LocationPickerView_Previews: PreviewProvider {
    static var previews: some View {
        LocationPickerView(
            selectedLocation: .constant(nil),
            selectedSubLocation: .constant(nil)
        )
    }
}