import UIKit

class RepoCellViewData {
    let title: String
    let description: String?
    let userName: String
    let forksCount: String
    let starsCount: String
    let userImageURL: String

    init(title: String,
         description: String?,
         userName: String,
         forksCount: String,
         starsCount: String,
         userImageURL: String) {
        self.title = title
        self.description = description
        self.userName = userName
        self.forksCount = forksCount
        self.starsCount = starsCount
        self.userImageURL = userImageURL
    }
}
