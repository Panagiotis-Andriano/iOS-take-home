import UIKit

final class EventsViewController: UIViewController {
    private let viewModel: EventsViewModel
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let emptyView = EmptyStateView(title: "No events found", message: "Try again later.")
    private let errorView = ErrorStateView(title: "Something went wrong.", message: "Please try again.")
    private var events: [Event] = []
    
    init(viewModel: EventsViewModel = EventsViewModel()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        self.title = "Events"
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("Use init(viewModel:) instead")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupTableView()
        setupStateViews()
        bindViewModel()
        viewModel.load()
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(EventCell.self, forCellReuseIdentifier: EventCell.reuseID)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 120
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupStateViews() {
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activityIndicator)

        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        emptyView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyView)
        NSLayoutConstraint.activate([
            emptyView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyView.leadingAnchor.constraint(greaterThanOrEqualTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            emptyView.trailingAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24)
        ])

        errorView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(errorView)
        NSLayoutConstraint.activate([
            errorView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            errorView.leadingAnchor.constraint(greaterThanOrEqualTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            errorView.trailingAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24)
        ])

        errorView.onRetry = { [weak self] in
            self?.viewModel.retry()
        }

        setVisibility(loading: false, showTable: false, showEmpty: false, showError: false)
    }

    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] newState in
            guard let self else { return }
            DispatchQueue.main.async {
                self.render(state: newState)
            }
        }
    }

    private func render(state: EventsScreenState) {
        switch state {
            case .loading:
                events = []
                tableView.reloadData()
                setVisibility(loading: true, showTable: false, showEmpty: false, showError: false)
            case .empty:
                events = []
                tableView.reloadData()
                setVisibility(loading: false, showTable: false, showEmpty: true, showError: false)
            case .error(let message):
                events = []
                tableView.reloadData()
                errorView.update(message: message)
                setVisibility(loading: false, showTable: false, showEmpty: false, showError: true)
            case .loaded(let loadedEvents):
                events = loadedEvents
                tableView.reloadData()
                setVisibility(loading: false, showTable: true, showEmpty: false, showError: false)
        }
    }

    private func setVisibility(loading: Bool, showTable: Bool, showEmpty: Bool, showError: Bool) {
        if loading {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
        tableView.isHidden = !showTable
        emptyView.isHidden = !showEmpty
        errorView.isHidden = !showError
    }
}

extension EventsViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        events.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: EventCell.reuseID, for: indexPath) as? EventCell else {
            return UITableViewCell()
        }
        cell.configure(with: events[indexPath.row])
        return cell
    }
}