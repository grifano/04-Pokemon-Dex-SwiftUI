//
//  ContentView.swift
//  04-Pokemon-Dex-SwiftUI
//
//  Created by sorlenko on 04/08/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \Pokemon.id, animation: .default) var pokedex: [Pokemon]

    @State private var searchText = ""
    @State private var isFavorite = false
    @State private var isShiny = false
    @State private var currentSelectedType: PokemonTypeFilter = .all

    let fetcher = FetchService()

    private var filteredPokedex: [Pokemon] {
        pokedex.filter { pokemon in
            (searchText.isEmpty || pokemon.name.localizedStandardContains(searchText)) &&
            (!isFavorite || pokemon.favorite) &&
            (currentSelectedType == .all || pokemon.types.contains(currentSelectedType.rawValue))
        }
    }
    
    var body: some View {
        if pokedex.isEmpty {
            ContentUnavailableView {
                Label("No pokemon!", image: .nopokemon)
            } description: {
                Text("There aren't any Pokemon yet.\nFetch some Pokemon to get started!")
            } actions: {
                Button("Get pokemons") {
                    getPokemon(from: 1)
                }
                .buttonStyle(.borderedProminent)
                .font(.system(size: 24))
            }
            
        } else {
            NavigationStack {
                List {
                    Section {
                        ForEach(filteredPokedex) { pokemon in
                            NavigationLink(value: pokemon) {
                                if pokemon.sprite == nil || pokemon.shiny == nil {
                                    AsyncImage(url: isShiny ? pokemon.shinyUrl : pokemon.spriteUrl) { image in
                                        image
                                            .resizable()
                                            .scaledToFit()
                                    } placeholder: {
                                        ProgressView()
                                    }
                                    .frame(width: 100, height: 100)
                                } else {
                                    (isShiny ? pokemon.shinyImage : pokemon.spriteImage)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 100, height: 100)
                                }
                                VStack(alignment: .leading) {
                                    HStack {
                                        Text(pokemon.name)
                                            .font(.system(size: 22, weight: .bold))
                                        if pokemon.favorite {
                                            Image(systemName: "star.fill")
                                                .tint(.black)
                                        }
                                    }
                                    HStack {
                                        ForEach(pokemon.types, id: \.self) { type in
                                            PillTagView(for: type)
                                        }
                                    }
                                }
                            }
                            .swipeActions(edge: .leading) {
                                Button(pokemon.favorite ? "Remove from favorite" : "Add to favorite", systemImage: "star") {
                                    pokemon.favorite.toggle()
                                    do {
                                        try modelContext.save()
                                    } catch {
                                        print(error)
                                    }
                                }
                                .tint(pokemon.favorite ? .gray : .yellow)
                            }
                        }
                    } footer: {
                        if pokedex.count < 151 {
                            ContentUnavailableView {
                                Label("Missing Pokemon!", image: .nopokemon)
                            } description: {
                                Text("The fetch was interrupted!\nFetch the rest of the Pokemon.")
                            } actions: {
                                Button("Get pokemons") {
                                    getPokemon(from: pokedex.count + 1)
                                }
                                .buttonStyle(.borderedProminent)
                                .font(.system(size: 24))
                            }
                        }
                    }
                }
                .navigationTitle("Pokemon")
                .searchable(text: $searchText, prompt: "Find a pokemon")
                .animation(.default, value: searchText)
                .navigationDestination(for: Pokemon.self, destination: { pokemon in
                    PokemonDetailsView(pokemon: pokemon)
                })
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Menu {
                            Picker("Filter", selection: $currentSelectedType.animation(.default)) {
                                ForEach(PokemonTypeFilter.allCases, id: \.self) { item in
                                    Label {
                                        Text(item.rawValue)
                                    } icon: {
                                        Image(systemName: "circle.fill")
                                            .tint(Color.fromAsset(item.rawValue.capitalized))
                                    }
                                }
                            }
                        } label: {
                            Image(systemName: "slider.horizontal.3")
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            withAnimation {
                                isShiny.toggle()
                            }
                        } label: {
                            Image(systemName: isShiny ? "wand.and.outline" : "wand.and.stars")
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            withAnimation {
                                isFavorite.toggle()
                            }
                        } label: {
                            Label("Show favorite", systemImage: isFavorite ? "star.fill"  : "star")
                        }
                    }
                }
            }
        }
    }
    
    private func getPokemon(from id: Int) {
        Task {
            for id in id..<152 {
                do {
                    let fetchedPokemon = try await fetcher.fetchPokemon(id)
                    modelContext.insert(fetchedPokemon)
                } catch {
                    print(error)
                }
            }
            
            storeSprires()
        }
    }
    
    private func storeSprires() {
        Task {
            do {
                for pokemon in pokedex {
                    pokemon.sprite = try await URLSession.shared.data(from: pokemon.spriteUrl).0
                    pokemon.shiny = try await URLSession.shared.data(from: pokemon.shinyUrl).0
                    
                    try modelContext.save()
                    print("Stored sprites: \(pokemon.id): \(pokemon.name.capitalized)")
                }
            } catch {
                print(error)
            }
        }
    }
}

#Preview {
    ContentView().modelContainer(PersistenceController.preview)
}
