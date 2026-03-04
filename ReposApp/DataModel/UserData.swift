import UIKit

struct UserData: Codable {
    let username: String
    let avatarImageURL: String

    enum CodingKeys: String, CodingKey {
        case username = "login"
        case avatarImageURL = "avatar_url"
    }
}
