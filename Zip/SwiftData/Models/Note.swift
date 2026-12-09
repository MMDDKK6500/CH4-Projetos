//
//  Note.swift
//  Projetos
//
//  Created by João Duque Nardelli Wandermuren on 24/08/26.
//
//

public import Foundation
public import SwiftData

@Model public class Note {
    var date: Date = Date()
    var id_note: UUID = UUID()
    var text: String = ""
    var title: String = ""
    var project: Project?

    public init(date: Date, id_note: UUID, text: String, title: String) {
        self.date = date
        self.id_note = id_note
        self.text = text
        self.title = title

    }

}
