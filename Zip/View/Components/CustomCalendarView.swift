//
//  CustomCalendarView.swift
//
//  Source - https://stackoverflow.com/q/76493800
//  Posted by kitchen800
//  Retrieved 2026-08-13, License - CC BY-SA 4.0
//
//  Edited by João Duque Nardelli Wandermuren
//

import SwiftData
import SwiftUI

struct CustomCalendarView: View {

    @Environment(\.modelContext) private var context

    let daySelect: (_ selectedDate: Date) -> Void

    let projeto: Project

    @State var vm: CustomCalendarViewModel

    @State var startDate: Date
    @State var endDate: Date

    init(
        daySelect: @escaping (_ selectedDate: Date) -> Void,
        projeto: Project,
        moc: ModelContext
    ) {

        self.daySelect = daySelect
        self.projeto = projeto

        _vm = State(
            initialValue: CustomCalendarViewModel(
                moc: moc,
                project: projeto
            )
        )
        _startDate = State(initialValue: projeto.start)
        _endDate = State(initialValue: projeto.end)
    }

    var body: some View {
        VStack {
            HStack {
                Text(vm.monthYearFormatter.string(from: vm.selectedDate))
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)

                Spacer()

                Button(action: {
                    vm.navigateToPreviousMonth()
                }) {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundStyle(Color.primary)
                }
                .frame(minWidth: 44, minHeight: 44)
                .accessibilityLabel("Mês anterior")
                .padding(.trailing, 8)

                Button(action: {
                    vm.navigateToNextMonth()
                }) {
                    Image(systemName: "chevron.right")
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundStyle(Color.primary)
                }
                .frame(minWidth: 44, minHeight: 44)
                .accessibilityLabel("Próximo mês")
                .padding(.leading, 8)
            }
            .padding(.bottom, 20)

            HStack {
                ForEach(vm.daysOfWeek, id: \.self) { day in
                    Text(LocalizedStringKey(day))
                        .font(.footnote)
                        .bold()
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .accessibilityHidden(true)
                }
            }

            LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 7)) {
                // Source - https://stackoverflow.com/a/76494440
                // Posted by Sweeper
                // Retrieved 2026-08-13, License - CC BY-SA 4.0

                ForEach(
                    0..<vm.numberOfLeadingSpacesInMonth(of: vm.selectedDate),
                    id: \.self
                ) { i in
                    Spacer().id("Spacer \(i)")
                }

                ForEach(1...vm.daysInMonth(date: vm.selectedDate), id: \.self) {
                    day in
                    Button {
                        daySelect(vm.date(withDay: day))
                        vm.selectDate(day: day)
                    } label: {
                        Text("\(day)")
                            .font(.headline)
                            .fontWeight(.medium)
                            .frame(minWidth: 44, minHeight: 44)
                            .background(vm.dayBackgroundColor(for: day))
                            .foregroundColor(vm.dayForegroundColor(for: day))
                            .clipShape(
                                .circle
                            )
                            .overlay(
                                Circle().stroke(
                                    .blue,
                                    lineWidth: Calendar.current.isDate(
                                        vm.selectedDate,
                                        equalTo: Date(),
                                        toGranularity: .month
                                    )
                                        && Calendar.current.isDate(
                                            Date(),
                                            equalTo: vm.date(withDay: day),
                                            toGranularity: .day
                                        ) ? 1 : 0
                                )
                            )

                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(vm.date(withDay: day).formatted(date: .complete, time: .omitted))
                    .accessibilityValue(dayAccessibilityValue(day))
                    .accessibilityAddTraits(
                        Calendar.current.isDate(vm.selectedDate, inSameDayAs: vm.date(withDay: day))
                            ? [.isSelected] : []
                    )

                }
            }

            Divider()

            DatePicker(
                selection: $endDate,
                label: {
                    Text("Prazo Final")
                }
            )
            .onChange(of: endDate) {
                projeto.end = endDate
                vm.updateEndDate(to: endDate)
            }
            .padding(.top, 8)
        }
        .padding()
    }

    private func dayAccessibilityValue(_ day: Int) -> String {
        var details: [String] = []
        if Calendar.current.isDateInToday(vm.date(withDay: day)) { details.append("Hoje") }
        if vm.hasNote(on: day) { details.append("Com anotações") }
        if vm.hasTask(on: day) { details.append("Com tarefas") }
        return details.joined(separator: ", ")
    }
}
