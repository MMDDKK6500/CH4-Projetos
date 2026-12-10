//
//  ProjetoView.swift
//  Projetos
//
//  Created by João Duque Nardelli Wandermuren on 13/08/26.
//

import SwiftData
import SwiftUI

struct ProjectView: View {

    let moc: ModelContext
    @Environment(\.dismiss) var dismiss

    @State var vm: ProjectViewModel

    @State var creatingNewTask: Bool = false
    @State var editProject: Bool = false
    @State var isNotesExpanded: Bool = false

    @State var confirmationShown: Bool = false

    init(project: Project, moc: ModelContext) {
        self.moc = moc
        _vm = State(initialValue: ProjectViewModel(project: project, moc: moc))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                VStack(alignment: .leading) {
                    Text("Cronograma")
                        .accessibilityAddTraits(.isHeader)
                        .font(.title3)
                        .bold()
                        .foregroundStyle(vm.textColor)
                    CustomCalendarView(
                        daySelect: vm.daySelect,
                        projeto: vm.project,
                        moc: moc
                    )
                    .modifier { content in
                        if #available(iOS 26, *) {
                            content.glassEffect(.regular, in: RoundedRectangle(cornerRadius: 26))
                        } else {
                            content.background(.regularMaterial, in: .rect(cornerRadius: 16))
                        }
                    }
                    .padding(.bottom, 10)
                    Text(
                        "Anotações do dia: \(vm.selectedDate.formatted(date: .numeric, time: .omitted))"
                    )
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundStyle(vm.textColor)

                    Spacer()

                    if vm.dailyNotes.isEmpty {
                        Text("Nenhuma anotação feita para este dia ainda")
                            .font(.callout)
                            .foregroundStyle(vm.textColor)
                    } else {
                        let displayedNotes =
                            isNotesExpanded
                            ? vm.dailyNotes : Array(vm.dailyNotes.prefix(3))

                        LazyVStack(alignment: .leading) {
                            ForEach(displayedNotes) { note in
                                NavigationLink {
                                    NoteView(note: note, moc: moc)
                                } label: {
                                    VStack {
                                        HStack {
                                            VStack(alignment: .leading) {
                                                Text(note.title)
                                                    .lineLimit(1)

                                                Text(note.text)
                                                    .lineLimit(3)
                                                    .font(.subheadline)
                                                    .foregroundStyle(.secondary)
                                            }
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .fontWeight(.medium)
                                                .foregroundStyle(.secondary)
                                                .accessibilityHidden(true)
                                        }
                                        if vm.dailyNotes.last != note {
                                            Rectangle()
                                                .fill(.tertiary)
                                                .frame(height: 1)
                                        }
                                    }
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                        .background(
                            .background.opacity(0.5)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 26))
                        if isNotesExpanded && vm.dailyNotes.count > 3 {
                            Button {
                                withAnimation(.spring()) {
                                    isNotesExpanded = false
                                }
                            } label: {
                                Text("Mostrar menos")
                                    .font(.footnote.bold())
                                    .foregroundStyle(.primary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        Color(UIColor.systemBackground),
                                        in: Capsule()
                                    )
                                    .shadow(
                                        color: .black.opacity(0.15),
                                        radius: 3,
                                        y: 1
                                    )
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 8)
                        }
                    }
                }
                .padding()
                .overlay(alignment: .bottom) {
                    if vm.dailyNotes.count > 3 && !isNotesExpanded {
                        ZStack(alignment: .bottom) {
                            VariableBlurView(
                                maxBlurRadius: 5,
                                direction: .blurredBottomClearTop
                            )
                            .frame(height: 100)
                            .allowsHitTesting(false)

                            Button {
                                withAnimation(.spring()) {
                                    isNotesExpanded = true
                                }
                            } label: {
                                Text("Ver todas")
                                    .font(.footnote.bold())
                                    .foregroundStyle(.primary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        Color(UIColor.systemBackground),
                                        in: Capsule()
                                    )
                                    .shadow(
                                        color: .black.opacity(0.15),
                                        radius: 5,
                                        y: 2
                                    )
                            }
                            .padding(.bottom, 15)
                        }
                    }
                }
                .background(
                    Rectangle()
                        .fill(vm.backgroundColor)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 26)
                )

                Text("Tarefas do projeto \(vm.project.name)")
                    .accessibilityAddTraits(.isHeader)
                    .font(.title2.bold())
                    .padding(.vertical, 18)

                Picker("Status das tarefas", selection: $vm.segmented) {
                    Text("A Fazer").tag(TaskStatus.toDo)
                    Text("Em Andamento").tag(TaskStatus.inProgress)
                    Text("Concluído").tag(TaskStatus.completed)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.bottom, 10)

                LazyVGrid(
                    columns: [
                        GridItem(),
                        GridItem(),
                    ],
                    alignment: .center,
                    spacing: 10
                ) {
                    ForEach(vm.filteredTasks) { task in
                        PostIt(task: task)
                    }
                }
                .animation(.spring(), value: vm.filteredTasks)
                Spacer()
            }
            .padding()
        }

        .sheet(isPresented: $creatingNewTask) {
            SheetCreation(project: vm.project, selectedDate: vm.selectedDate)
        }
        .sheet(isPresented: $editProject) {
            SheetNewProject(project: vm.project)
        }

        .alert("Confirmação", isPresented: $confirmationShown) {
            Button("Deletar", role: .destructive) {
                if vm.deleteProject() {
                    dismiss()
                }
            }
            Button("Cancelar", role: .cancel) {

            }
        } message: {
            Text("Você tem certeza que quer deletar esse projeto?")
        }

        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("Adicionar tarefa ou anotação", systemImage: "plus") {
                    creatingNewTask.toggle()
                }
                Menu("Opções do projeto", systemImage: "ellipsis") {
                    Button("Editar projeto", systemImage: "pencil") {

                        editProject.toggle()

                    }
                    Button(
                        "Deletar projeto",
                        systemImage: "trash",
                        role: .destructive
                    ) {
                        confirmationShown.toggle()
                    }
                }
            }
        }
        .navigationTitle(vm.project.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarTitleDisplayMode(.inlineLarge)

    }
}
