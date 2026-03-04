import UIKit

protocol RepoCellViewDelegate: AnyObject {
    func fetchUserImage(imageURL: URL, completion: @escaping ((UIImage?) -> Void))
}

class RepoCellView: UICollectionViewCell {

    private let containerStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.spacing = 16
        stackView.alignment = .center
        return stackView
    }()

    private let userImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "person.circle.fill")
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let infoStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 4
        stackView.alignment = .leading
        return stackView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 16)
        label.numberOfLines = 0
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 12)
        label.numberOfLines = 0
        return label
    }()

    private let starForkAuthorStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.spacing = 8
        return stackView
    }()

    private let starLockupView = RepoIconLockupView()

    private let forkLockupView = RepoIconLockupView()

    private let authorLockupView = RepoIconLockupView()

    weak var delegate: RepoCellViewDelegate?

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.layer.borderColor = UIColor.black.cgColor
        contentView.layer.cornerRadius = 16
        contentView.layer.borderWidth = 1.5
        setupViewHierarchy()
        setupViewLayout()
    }

    func bind(viewData: RepoCellViewData) {
        titleLabel.text = viewData.title
        descriptionLabel.text = viewData.description
        starLockupView.bind(
            viewData: RepoIconLockupViewData(
                title: viewData.starsCount,
                iconImage: UIImage(systemName: "star.circle.fill")
            )
        )
        forkLockupView.bind(
            viewData: RepoIconLockupViewData(
                title: viewData.forksCount,
                iconImage: UIImage(systemName: "tuningfork")
            )
        )
        authorLockupView.bind(
            viewData: RepoIconLockupViewData(
                title: viewData.userName,
                iconImage: UIImage(systemName: "person.circle.fill")
            )
        )

        guard let imageURL = URL(string: viewData.userImageURL) else {
            return
        }
        delegate?.fetchUserImage(imageURL: imageURL) { [weak self] image in
            DispatchQueue.main.async {
                guard let image else {
                    self?.userImageView.image = UIImage(systemName: "network.slash")
                    return
                }
                self?.userImageView.image = image
            }
        }
    }

    private func setupViewHierarchy() {
        contentView.addSubview(containerStackView)
        containerStackView.addArrangedSubview(userImageView)
        containerStackView.addArrangedSubview(infoStackView)
        infoStackView.addArrangedSubview(titleLabel)
        infoStackView.addArrangedSubview(descriptionLabel)
        infoStackView.addArrangedSubview(starForkAuthorStackView)
        starForkAuthorStackView.addArrangedSubview(authorLockupView)
        starForkAuthorStackView.addArrangedSubview(starLockupView)
        starForkAuthorStackView.addArrangedSubview(forkLockupView)
    }

    private func setupViewLayout() {
        NSLayoutConstraint.activate([
            userImageView.widthAnchor.constraint(equalToConstant: 50),
            userImageView.heightAnchor.constraint(equalTo: userImageView.widthAnchor),
            containerStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            containerStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            containerStackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            containerStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
        ])
    }
}
