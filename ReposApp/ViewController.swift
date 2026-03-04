import UIKit

class ViewController: UIViewController {

    private let containerStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 16
        return stackView
    }()

    private let collectionView: UICollectionView = {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewLayout())
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.isHidden = true
        return collectionView
    }()

    private let loadingContainerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.setContentHuggingPriority(.defaultLow, for: .vertical)
        return view
    }()

    private let loadingView: UIActivityIndicatorView = {
        let view = UIActivityIndicatorView(style: .large)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let headerLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.boldSystemFont(ofSize: 24)
        label.text = "Repositories"
        return label
    }()

    private let dataService = RepoDataService()

    private let errorView: RepoErrorView = {
        let view = RepoErrorView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()

    private var repos: [RepoData] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupViews()
        makeAPICall()
    }

    private func setupViews() {
        let size = NSCollectionLayoutSize(
            widthDimension: NSCollectionLayoutDimension.fractionalWidth(1),
            heightDimension: NSCollectionLayoutDimension.estimated(120)
        )
        let item = NSCollectionLayoutItem(layoutSize: size)
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: size, repeatingSubitem: item, count: 1)
        let section = NSCollectionLayoutSection(group: group)
        section.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 10, bottom: 10, trailing: 10)
        section.interGroupSpacing = 10
        let layout = UICollectionViewCompositionalLayout(section: section)
        collectionView.collectionViewLayout = layout
        collectionView.dataSource = self
        collectionView.register(RepoCellView.self, forCellWithReuseIdentifier: "RepoCellView")
        errorView.delegate = self
        setupViewHierarchy()
        setupViewLayout()
    }

    private func setupViewHierarchy() {
        view.addSubview(containerStackView)
        view.addSubview(errorView)
        loadingContainerView.addSubview(loadingView)
        containerStackView.addArrangedSubview(headerLabel)
        containerStackView.addArrangedSubview(loadingContainerView)
        containerStackView.addArrangedSubview(collectionView)
    }

    private func setupViewLayout() {
        NSLayoutConstraint.activate([
            loadingView.centerXAnchor.constraint(equalTo: loadingContainerView.centerXAnchor),
            loadingView.centerYAnchor.constraint(equalTo: loadingContainerView.centerYAnchor),
            errorView.topAnchor.constraint(equalTo: view.topAnchor),
            errorView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            errorView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            errorView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            containerStackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            containerStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            containerStackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            containerStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
        ])
    }

    @objc
    private func makeAPICall() {
        changeState(isLoading: true)
        Task {
            do {
                repos = try await dataService.makeAPICall()
                DispatchQueue.main.async { [weak self] in
                    guard let self else {
                        return
                    }
                    self.collectionView.reloadData()
                    self.changeState(isLoading: false)
                }
            } catch {
                DispatchQueue.main.async { [weak self] in
                    guard let self else {
                        return
                    }
                    self.errorView.isHidden = false
                    self.view.bringSubviewToFront(self.errorView)
                }
            }
        }
    }

    private func changeState(isLoading: Bool) {
        if isLoading {
            loadingView.startAnimating()
            collectionView.isHidden = true
            loadingContainerView.isHidden = false
        } else {
            loadingView.stopAnimating()
            collectionView.isHidden = false
            loadingContainerView.isHidden = true
        }
    }
}

extension ViewController: RepoCellViewDelegate {

    func fetchUserImage(imageURL: URL, completion: @escaping (UIImage?) -> Void) {
        Task {
            do {
                let image = try await dataService.fetchUserImage(from: imageURL)
                completion(image)
            } catch {
                completion(nil)
            }
        }
    }
}

extension ViewController: RepoErrorViewDelegate {

    func didTapRetryButton() {
        errorView.isHidden = true
        makeAPICall()
    }
}

extension ViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return repos.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let view = collectionView.dequeueReusableCell(withReuseIdentifier: "RepoCellView", for: indexPath) as? RepoCellView else {
            return UICollectionViewCell()
        }
        view.delegate = self
        let viewData = dataService.transform(repoData: repos[indexPath.item])
        view.bind(viewData: viewData)
        return view
    }
}
