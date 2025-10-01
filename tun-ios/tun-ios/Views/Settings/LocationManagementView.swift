//
//  LocationManagementView.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import SwiftUI
import Combine

struct LocationManagementView: View {
    @EnvironmentObject var locationViewModel: LocationViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var showingAddLocation = false
    @State private var showingDeleteAlert = false
    @State private var locationToDelete: Location?
    @State private var showingRestoreAlert = false
    
    // 预设位置数据
    private let defaultLocations = [
        DefaultLocationData(name: "客厅", description: "客厅存放区域", icon: "sofa", color: "#10B981"),
        DefaultLocationData(name: "厨房", description: "厨房存放区域", icon: "frying.pan", color: "#F59E0B"),
        DefaultLocationData(name: "卧室", description: "卧室存放区域", icon: "bed.double", color: "#8B5CF6"),
        DefaultLocationData(name: "卫生间", description: "卫生间存放区域", icon: "drop", color: "#06B6D4"),
        DefaultLocationData(name: "阳台", description: "阳台存放区域", icon: "sun.max", color: "#F97316")
    ]
    
    var body: some View {
        ZStack {
            // 背景渐变
            LinearGradient(
                gradient: Gradient(stops: [
                    .init(color: Color(hex: "#f8fafc"), location: 0.0),
                    .init(color: Color(hex: "#eff6ff").opacity(0.3), location: 1.0)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 顶部导航栏
                navigationHeader
                
                // 位置列表
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(locationViewModel.locations) { location in
                            LocationCardView(
                                location: location,
                                onEdit: { editLocation(location) },
                                onDelete: { deleteLocation(location) },
                                onToggleFavorite: { toggleFavorite(location) }
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 80)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            locationViewModel.loadLocations()
        }
        .sheet(isPresented: $showingAddLocation) {
            AddLocationView()
                .environmentObject(locationViewModel)
        }
        .alert("删除位置", isPresented: $showingDeleteAlert) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) {
                if let location = locationToDelete {
                    // TODO: 实现删除位置功能
                    print("删除位置: \(location.name)")
                }
            }
        } message: {
            Text("确定要删除这个位置吗？此操作无法撤销。")
        }
        .alert("恢复默认位置", isPresented: $showingRestoreAlert) {
            Button("取消", role: .cancel) {}
            Button("恢复", role: .destructive) {
                restoreDefaultLocations()
            }
        } message: {
            Text("这将恢复所有默认位置，确定继续吗？")
        }
    }
    
    // MARK: - Navigation Header
    private var navigationHeader: some View {
        VStack(spacing: 0) {
            HStack {
                // 返回按钮
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.primary)
                        .frame(width: 28, height: 28)
                        .background(Color.clear)
                        .cornerRadius(20)
                }
                
                Spacer()
                
                // 标题
                Text("位置管理")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.primary)
                
                Spacer()
                
                // 右侧按钮组
                HStack(spacing: 8) {
                    // 恢复默认按钮
                    Button(action: {
                        showingRestoreAlert = true
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 14, weight: .medium))
                            Text("恢复默认")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color(hex: "#45556c"))
                        .cornerRadius(20)
                    }
                    
                    // 添加按钮
                    Button(action: {
                        showingAddLocation = true
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "plus")
                                .font(.system(size: 14, weight: .medium))
                            Text("添加")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color(hex: "#155dfc"))
                        .cornerRadius(20)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            
            // 分割线
            Rectangle()
                .fill(Color(hex: "#e2e8f0"))
                .frame(height: 1)
        }
    }
    
    // MARK: - Actions
    private func editLocation(_ location: Location) {
        // TODO: 实现编辑位置功能
        print("编辑位置: \(location.name)")
    }
    
    private func deleteLocation(_ location: Location) {
        locationToDelete = location
        showingDeleteAlert = true
    }
    
    private func toggleFavorite(_ location: Location) {
        // TODO: 实现收藏功能
        print("切换收藏: \(location.name)")
    }
    
    private func restoreDefaultLocations() {
        // TODO: 实现恢复默认位置功能
        for defaultLocation in defaultLocations {
            let createRequest = CreateLocationRequest(
                name: defaultLocation.name,
                description: defaultLocation.description,
                icon: defaultLocation.icon,
                color: defaultLocation.color,
                isDefault: true,
                sortOrder: 0
            )
            locationViewModel.createLocation(createRequest)
        }
    }
}

// MARK: - Location Card View
struct LocationCardView: View {
    let location: Location
    let onEdit: () -> Void
    let onDelete: () -> Void
    let onToggleFavorite: () -> Void
    
    @State private var isFavorite = false
    
    var body: some View {
        HStack(spacing: 16) {
            // 位置图标
            ZStack {
                Circle()
                    .fill(Color(hex: location.color ?? "#10B981"))
                    .frame(width: 48, height: 48)
                
                Image(systemName: location.icon ?? "location")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
            }
            
            // 位置信息
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(location.name)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.primary)
                    
                    if location.isDefault {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.orange)
                    }
                    
                    Spacer()
                }
                
                if let description = location.description {
                    Text(description)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                HStack(spacing: 4) {
                    Image(systemName: "cube.box")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    
                    Text("0 个物品")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
            
            // 操作按钮组
            HStack(spacing: 8) {
                // 收藏按钮
                Button(action: onToggleFavorite) {
                    Image(systemName: isFavorite ? "star.fill" : "star")
                        .font(.system(size: 16))
                        .foregroundColor(isFavorite ? .orange : .secondary)
                        .frame(width: 32, height: 32)
                        .background(Color.clear)
                        .cornerRadius(20)
                }
                
                // 编辑按钮
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                        .frame(width: 32, height: 32)
                        .background(Color.clear)
                        .cornerRadius(20)
                }
                
                // 删除按钮
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 16))
                        .foregroundColor(.red)
                        .frame(width: 32, height: 32)
                        .background(Color.clear)
                        .cornerRadius(20)
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 1)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: -1)
    }
}

// MARK: - Default Location Data
struct DefaultLocationData {
    let name: String
    let description: String
    let icon: String
    let color: String
}



// MARK: - Preview
struct LocationManagementView_Previews: PreviewProvider {
    static var previews: some View {
        LocationManagementView()
            .environmentObject(LocationViewModel())
    }
}