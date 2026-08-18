//
//  PokemonDetailsView.swift
//  04-Pokemon-Dex-SwiftUI
//
//  Created by sorlenko on 16/08/2026.
//

import SwiftUI
import CoreData

struct PokemonDetailsView: View {
    @Environment(\.managedObjectContext) private var viewContex
    @EnvironmentObject private var pokemon: Pokemon
    
    @State private var showShiny = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Section {
                    ZStack {
                        Image(pokemon.background)
                            .resizable()
                            .scaledToFit()
                            .cornerRadius(20)
                        
                        if pokemon.sprite == nil || pokemon.shiny == nil {
                            AsyncImage(url: showShiny ? pokemon.spriteUrl : pokemon.shinyUrl) { image in
                                image
                                    .resizable()
                                    .scaledToFit()
                                    .shadow(color: .black.opacity(0.8), radius: 12)
                            } placeholder: {
                                ProgressView()
                            }
                        } else {
                            (showShiny ? pokemon.shinyImage : pokemon.spriteImage)
                                .interpolation(.none)
                                .resizable()
                                .scaledToFit()
                                .padding(.top, 50)
                                .shadow(color: .black, radius: 6)
                        }
                    }
                    
                    HStack {
                        ForEach(pokemon.types!, id: \.self) { type in
                            PillTagView(for: type)
                        }
                        Spacer()
                        
                        Button {
                            pokemon.favorite.toggle()
                            
                            do {
                                try viewContex.save()
                            } catch {
                                print(error)
                            }
                        } label: {
                            Image(systemName: pokemon.favorite ? "star.fill" : "star")
                                .font(.system(size: 24))
                                .tint(.yellow)
                        }
                    }
                    .padding(.vertical, 6)
                }
                
                Section {
                    StatsChartView(pokemon: pokemon)
                }
                .padding(.vertical, 8)
                .background(.gray.opacity(0.1))
                .clipShape(.rect(cornerRadius: 20))
                
            }
            .animation(.smooth, value: showShiny)
        }
        .navigationTitle(pokemon.name!.capitalized)
        .scrollIndicators(.hidden)
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
        .toolbar {
            ToolbarItem {
                Button {
                    showShiny.toggle()
                } label: {
                    Image(systemName: showShiny ? "wand.and.outline" : "wand.and.stars")
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        PokemonDetailsView()
            .environmentObject(PersistenceController.previewPokemon)
    }
}
