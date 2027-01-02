extension Array {
    mutating func moveItem(at index: Int, by distance: Int) {
        let destination = index + distance
        guard distance != 0, indices.contains(destination) else { return }
        let item = remove(at: index)
        insert(item, at: destination)
    }
}
