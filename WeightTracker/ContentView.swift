//
//  ContentView.swift
//  WeightTracker
//
//  Author: Coby Herba
//  Creation Date: 12/3/26
//  Class: CIT 4023 "Applied Mobile Development"
//  Professor: Veronica McGowan
//

import SwiftUI
import SwiftData
import Charts

@Model
class WeightEntry {
    var id = UUID()
    var mass: Double
    var unit: String
    var date: Date
    
    init(mass: Measurement<UnitMass>, unit: String, date: Date) {
        self.mass = mass.value
        self.unit = mass.unit.symbol
        self.date = date
    }
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WeightEntry.date, order: .forward) private var entries: [WeightEntry]
    
    @State private var appInput: Double = 0
    @State private var appUnit: UnitMass = .pounds
    @State private var appDate = Date.now
    
    let units: [UnitMass] = [.pounds, .kilograms]
    
    var body: some View {
        NavigationStack {
            Form {
                
                Section {
                    if entries.isEmpty {
                        VStack(alignment: .leading) {
                            Text("Your weight will be displayed here.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        let min = entries.map(\.date).min() ?? .now
                        let max = entries.map(\.date).max() ?? .now
                        let buffer: TimeInterval = 3600 * 12 * 2
                        Chart(entries) { entry in
                            LineMark(
                                x: .value("Date", entry.date),
                                y: .value("Weight", entry.mass)
                            )
                            .symbol(.circle)
                            PointMark(
                                x: .value("Date", entry.date),
                                y: .value("Weight", entry.mass)
                            )
                            .symbolSize(50)
                            .annotation(position: .top) {
                                let mass = entry.mass.formatted(.number.precision(.fractionLength(1)))
                                let time = entry.date.formatted(date: .omitted, time: .shortened)
                                Text("\(time)\n\(mass) \(appUnit.symbol)")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .frame(height: 300)
                        .chartXScale(domain: min.addingTimeInterval(-buffer)...max.addingTimeInterval(buffer))
                        .chartScrollableAxes(.horizontal)
                        .chartXVisibleDomain(length: 3600 * 24 * 7)
                        .chartXAxis {
                            AxisMarks(values: .stride(by:. day)) { value in
                                AxisGridLine()
                                AxisTick()
                                AxisValueLabel(format: .dateTime.month(.defaultDigits).day(), centered: true)
                            }
                        }
                        .chartYAxis {
                            AxisMarks { value in
                                AxisGridLine()
                                AxisTick()
                                if let value = value.as(Double.self) {
                                    let measurement = Measurement(value: value, unit: appUnit)
                                    let mass = measurement.value.formatted(.number.precision(.fractionLength(1)))
                                    AxisValueLabel("\(mass) \(appUnit.symbol)")
                                }
                            }
                        }
                    }
                } header: {
                    Text("Graph View")
                }

                Section {
                    DisclosureGroup {
                        VStack(alignment: .leading, spacing: 16) {
                            VStack(alignment: .leading) {
                                Text("Weight")
                                    .foregroundStyle(.secondary)
                                HStack {
                                    TextField("Enter weight", value: $appInput, format: .number)
                                        .textFieldStyle(.roundedBorder)
                                        .keyboardType(.numberPad)
                                        .frame(width: 150)
                                        .labelsHidden()
                                    Text("\(appUnit.symbol)")
                                        .foregroundStyle(.secondary)
                                }
                            }
                            VStack(alignment: .leading) {
                                Text("Date and Time")
                                    .foregroundStyle(.secondary)
                                DatePicker("", selection: $appDate, displayedComponents:  [.date, .hourAndMinute])
                                    .padding(.bottom, 5)
                            }
                            Button("Record weight") {
                                let mass = Measurement(value: appInput, unit: appUnit)
                                let entry = WeightEntry(mass: mass, unit: appUnit.symbol, date: appDate)
                                modelContext.insert(entry)
                                try? modelContext.save()
                                appInput = 0
                                appDate = Date.now
                            }
                            .buttonStyle(.borderedProminent)
                            .frame(maxWidth: .infinity)
                            .padding()
                        }
                    } label: {
                        Text("Record Weight")
                            .fontWeight(.medium)
                    }
                }
                
                Section {
                    DisclosureGroup {
                        if entries.isEmpty {
                            VStack(alignment: .leading) {
                                Text("No weight recorded")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        } else {
                            ForEach(entries) { entry in
                                HStack {
                                    let mass = entry.mass.formatted(.number.precision(.fractionLength(1)))
                                    let date = entry.date.formatted(date: .numeric, time: .omitted)
                                    let time = entry.date.formatted(date: .omitted, time: .shortened)
                                    Text("\(date) @ \(time)\n\(mass) \(appUnit.symbol)")
                                        .foregroundStyle(.secondary)
                                }
                                .contextMenu {
                                    Button("Delete entry", role: .destructive) {
                                        modelContext.delete(entry)
                                        try? modelContext.save()
                                    }
                                }
                            }
                        }
                        Text("To remove an entry, tap and hold within its borders until the context menu appears.")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    } label: {
                        Text("Entry Log")
                            .fontWeight(.medium)
                    }
                    .tint(.green)
                }
            }
            .navigationTitle("Weight Tracker")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Picker("Preferred Mass Unit", selection: $appUnit) {
                        ForEach(units, id: \.self) { unit in
                            Text(unit.symbol)
                                .tag(unit)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 100)
                    .onChange(of: appUnit) { old, new in
                        convertWeight()
                    }
                }
            }
        }
    }
    func convertWeight() {
        for entry in entries {
            if appUnit == .pounds {
                entry.unit = "lb"
                entry.mass = Measurement(value: entry.mass, unit: UnitMass.kilograms)
                    .converted(to: .pounds)
                    .value
                try? modelContext.save()
            } else {
                entry.unit = "kg"
                entry.mass = Measurement(value: entry.mass, unit: UnitMass.pounds)
                    .converted(to: .kilograms)
                    .value
                try? modelContext.save()
            }
        }
    }
}
