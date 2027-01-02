enum ResolvedBookEntry {
    case sequence(id: PoemSequence.ID, title: String, poems: [Poem])
    case prose(Prose)
}
