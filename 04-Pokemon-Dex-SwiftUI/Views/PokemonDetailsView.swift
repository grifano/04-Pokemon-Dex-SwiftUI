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
            ZStack {
                Image(.normalgrasselectricpoisonfairy)
                    .resizable()
                    .scaledToFit()
                    .cornerRadius(20)
                
                AsyncImage(url: pokemon.shiny) { image in
                    image
                        .resizable()
                        .scaledToFit()
                        .shadow(color: .black.opacity(0.8), radius: 12)
                } placeholder: {
                    ProgressView()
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
            .padding(.top, 4)
        }
        .navigationTitle(pokemon.name!.capitalized)
        .padding(.horizontal, 20)
    }
}

#Preview {
    NavigationStack {
        PokemonDetailsView()
            .environmentObject(PersistenceController.previewPokemon)
    }
}
