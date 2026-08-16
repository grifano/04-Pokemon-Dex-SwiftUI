//
//  StatsChartView.swift
//  04-Pokemon-Dex-SwiftUI
//
//  Created by sorlenko on 16/08/2026.
//

import SwiftUI
import Charts

struct StatsChartView: View {
    let pokemon: Pokemon
    
    var body: some View {
        Chart(pokemon.stats) {stat in
            BarMark(x: .value("Value", stat.value), y: .value("Stat", stat.name))
                .cornerRadius(.infinity)
                .shadow(color: pokemon.typeColor.opacity(0.6), radius: 6)
                .annotation(position: .trailing) {
                    Text("\(stat.value)")
                        .foregroundStyle(.secondary)
                        .font(.subheadline)
                        .padding(.top, -4)
                }
        }
        .frame(height: 240)
        .foregroundStyle(pokemon.typeColor)
        .chartXScale(domain: 0...pokemon.highestStat.value+10)
        .chartXAxis {
            AxisMarks { _ in
                    AxisValueLabel()
                }
        }
        .chartYAxis {
            AxisMarks { _ in
                    AxisValueLabel()
                }
        }
    }
}

#Preview {
    StatsChartView(pokemon: PersistenceController.previewPokemon)
}
