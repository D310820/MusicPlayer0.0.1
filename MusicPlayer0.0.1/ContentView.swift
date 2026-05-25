//
//  ContentView.swift
//  MusicPlayer0.0.1
//
//  Created by Jose Daniel Espinoza Gomez on 21/05/26.
import SwiftUI
import Convinate

struct ContentView: View {
    @StateObject private var viewModel = SongViewModel()
    @StateObject private var authViewModel = AuthViewModel()
    @State private var showPlayer = false
    @State private var showAddSong = false
    @State private var showProfile = false
    
    var body: some View {
        NavigationStack {
            VStack {
                // Header con perfil
                HStack {
                    VStack(alignment: .leading) {
                        Text("Hola, \(authViewModel.currentSession?.username ?? "Usuario")")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("Tu biblioteca musical")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Button(action: { showProfile = true }) {
                        Circle()
                            .fill(Color.blue.opacity(0.2))
                            .frame(width: 45, height: 45)
                            .overlay(
                                Image(systemName: "person.fill")
                                    .foregroundColor(.blue)
                            )
                    }
                }
                .padding(.horizontal)
                
                // Barra de búsqueda
                TextField("Buscar por canción o artista", text: $viewModel.searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)
                
                // Filtro por género
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(viewModel.genres, id: \.self) { genre in
                            FilterChip(
                                title: genre,
                                isSelected: viewModel.selectedGenre == genre
                            ) {
                                viewModel.selectedGenre = genre
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Lista de canciones
                List {
                    ForEach(viewModel.filteredSongs) { song in
                        SongRow(song: song, viewModel: viewModel)
                            .onTapGesture {
                                viewModel.playSong(song)
                                showPlayer = true
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    viewModel.deleteSong(song)
                                } label: {
                                    Label("Eliminar", systemImage: "trash")
                                }
                                
                                Button {
                                    // Editar
                                    let editView = EditSongView(viewModel: viewModel, song: song)
                                    // Presentar edit view
                                } label: {
                                    Label("Editar", systemImage: "pencil")
                                }
                                .tint(.blue)
                            }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            let song = viewModel.filteredSongs[index]
                            viewModel.deleteSong(song)
                        }
                    }
                }
                .listStyle(PlainListStyle())
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showAddSong) {
                AddSongView(viewModel: viewModel)
            }
            .sheet(isPresented: $showPlayer) {
                if let song = viewModel.currentSong {
                    PlayerView(viewModel: viewModel, song: song)
                }
            }
            .sheet(isPresented: $showProfile) {
                ProfileView(authViewModel: authViewModel)
            }
        }
        .onAppear {
            viewModel.loadSongs()
        }
    }
}

// Vista de perfil del usuario (Pantalla adicional)
struct ProfileView: View {
    @ObservedObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteAlert = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                // Avatar
                Circle()
                    .fill(Color.blue.opacity(0.2))
                    .frame(width: 100, height: 100)
                    .overlay(
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.blue)
                    )
                
                // Info del usuario
                VStack(spacing: 15) {
                    InfoRow(icon: "person", title: "Usuario", value: authViewModel.currentSession?.username ?? "")
                    InfoRow(icon: "envelope", title: "Correo", value: authViewModel.currentSession?.email ?? "")
                    InfoRow(icon: "calendar", title: "Miembro desde", value: formatDate(authViewModel.currentSession?.loginDate ?? Date()))
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Botones
                VStack(spacing: 15) {
                    Button(action: {
                        authViewModel.logout()
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Cerrar Sesión")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .foregroundColor(.red)
                        .cornerRadius(12)
                    }
                    
                    Button(action: { showDeleteAlert = true }) {
                        HStack {
                            Image(systemName: "trash")
                            Text("Eliminar Cuenta")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red.opacity(0.05))
                        .foregroundColor(.red)
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 30)
            }
            .navigationTitle("Mi Perfil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
            .alert("Eliminar cuenta", isPresented: $showDeleteAlert) {
                Button("Cancelar", role: .cancel) { }
                Button("Eliminar", role: .destructive) {
                    _ = authViewModel.deleteAccount()
                    dismiss()
                }
            } message: {
                Text("¿Estás seguro? Esta acción no se puede deshacer y perderás todas tus canciones guardadas.")
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter.string(from: date)
    }
}

struct InfoRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 30)
            VStack(alignment: .leading) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.body)
            }
            Spacer()
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(10)
    }
}

