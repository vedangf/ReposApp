struct RepoData: Codable {
    let title: String
    let description: String?
    let stars: Int
    let forks: Int
    let userData: UserData

    enum CodingKeys: String, CodingKey {
        case title = "name"
        case description = "description"
        case stars = "stargazers_count"
        case forks = "forks_count"
        case userData = "owner"
    }
}
