//
//  SheetNewTask.swift
//  Projetos
//
//  Created by Maria Clara Fernandes Bessa on 17/08/26.
//

import SwiftData
import SwiftUI

struct EditTask: View {

    @State var vm: NewTaskViewModel

    var textLengh: Int = 128

    let project: Project

    let task: ProjectTask?

    @Environment(\.modelContext) var moc
    @Environment(\.dismiss) var dismiss

    init(project: Project, task: ProjectTask?) {
        self.task = task
        self.project = project
        _vm = State(initialValue: NewTaskViewModel(task: task))
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Título da Tarefa")) {
                    TextField("Título", text: $vm.titleTask)
                }

                Section(header: Text("Descrição da Tarefa")) {
                    TextField(
                        "Fale brevemente sobre sua tarefa.",
                        text: $vm.descriptionTask,
                        axis: .vertical
                    )
                    .accessibilityLabel("Descrição da tarefa")
                    .lineLimit(6...6)
                    .onChange(
                        of: vm.descriptionTask,
                        {
                            vm.descriptionTask = String(
                                vm.descriptionTask.prefix(textLengh)
                            )
                        }
                    )

                }
                Section(header: Text("Lembrete")) {
                    HStack {
                        Text("Dia Inteiro")
                        Spacer()
                        Toggle("Dia inteiro", isOn: $vm.toggleAllDay)
                            .labelsHidden()
                            .tint(Color.lightBlue)
                    }
                    HStack {
                        Text("Começa")
                        Spacer()
                        DatePicker(
                            "Início da tarefa",
                            selection: $vm.startDate,
                            displayedComponents: vm.toggleAllDay
                                ? [.date] : [.date, .hourAndMinute]
                        )
                        .labelsHidden()
                    }
                    .onAppear {
                        NotificationManager.shared.requestAuthorization()
                    }

                    HStack {
                        Text("Termina")
                        Spacer()
                        DatePicker(
                            "Término da tarefa",
                            selection: $vm.endDate,
                            displayedComponents: vm.toggleAllDay
                                ? [.date] : [.date, .hourAndMinute]
                        )
                        .labelsHidden()
                    }

                    Picker("Notificação", selection: $vm.selectionNotification)
                    {
                        ForEach(NotificationOptions.allCases, id: \.self) {
                            option in
                            Text(option.toString)
                        }
                    }

                }
                .onChange(of: [vm.endDate, vm.startDate]) {
                    if vm.endDate < vm.startDate {
                        vm.endDate = vm.startDate
                    }
                }

                Section(header: Text("Personalização")) {
                    HStack {
                        Text("Cor da Tarefa")
                        Spacer()
                        ColorPickerView(colorValue: $vm.colorValue)
                    }
                    Picker("Status da Tarefa", selection: $vm.selectionStatus) {
                        ForEach(TaskStatus.allCases, id: \.self) { option in
                            Text(option.toString)
                        }
                    }
                }
            }
            .navigationTitle("Editar tarefa")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar", systemImage: "xmark", role: .cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar", systemImage: "checkmark") {

                        vm.editTask(
                            moc: moc
                        )

                        if !vm.createError {
                            dismiss()
                        }
                    }
                }
            }
        }

        .alert("Error", isPresented: $vm.createError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Por favor preencher todos os campos no formulário")
        }
    }
}
