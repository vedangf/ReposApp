import UIKit

protocol RepoErrorViewDelegate: AnyObject {
    func didTapRetryButton()
}

class RepoErrorView: UIView {

    private let containerStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.alignment = .center
        return stackView
    }()

    private let errorIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "network.slash")
        return imageView
    }()

    private let errorLabel: UILabel = {
        let label = UILabel()
        label.text = "There is an issue with the network. Please try again"
        label.font = .systemFont(ofSize: 12)
        return label
    }()

    private let retryButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Retry", for: .normal)
        return button
    }()

    weak var delegate: RepoErrorViewDelegate?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
        setupView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupView() {
        retryButton.addTarget(self, action: #selector(retryButtonTapped), for: .touchUpInside)
        addSubview(containerStackView)
        containerStackView.addArrangedSubview(errorIconImageView)
        containerStackView.addArrangedSubview(errorLabel)
        containerStackView.addArrangedSubview(retryButton)

        NSLayoutConstraint.activate([
            errorIconImageView.heightAnchor.constraint(equalToConstant: 50),
            errorIconImageView.heightAnchor.constraint(equalTo: errorIconImageView.widthAnchor),
            containerStackView.centerXAnchor.constraint(equalTo: centerXAnchor),
            containerStackView.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    @objc
    private func retryButtonTapped() {
        delegate?.didTapRetryButton()
    }
}
