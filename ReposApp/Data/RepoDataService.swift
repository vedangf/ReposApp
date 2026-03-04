import Foundation
import UIKit

class RepoDataService {

    static let defaultAPIURL = "https://api.github.com/orgs/square/repos"

    private let session: URLSession
    private let apiURL: String

    init(session: URLSession = .shared, apiURL: String = RepoDataService.defaultAPIURL) {
        self.session = session
        self.apiURL = apiURL
    }

    func makeAPICall() async throws -> [RepoData] {
        guard let url = URL(string: apiURL) else {
            throw URLError(.badURL)
        }
        let (data, _) = try await session.data(from: url)
        let decoder = JSONDecoder()
        return try decoder.decode([RepoData].self, from: data)
    }

    func fetchUserImage(from url: URL) async throws -> UIImage {
        let (data, _) = try await session.data(from: url)
        guard let image = UIImage(data: data) else {
            throw DecodingError.typeMismatch(
                UIImage.self,
                DecodingError.Context(codingPath: [], debugDescription: "Failed to create UIImage from data")
            )
        }
        return image
    }

    func transform(repoData: RepoData) -> RepoCellViewData {
        return RepoCellViewData(
            title: repoData.title,
            description: repoData.description,
            userName: repoData.userData.username,
            forksCount: repoData.forks.formatted(),
            starsCount: repoData.stars.formatted(),
            userImageURL: repoData.userData.avatarImageURL
        )
    }
}

