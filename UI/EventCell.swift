import UIKit

final class EventCell: UITableViewCell {
    static let reuseID = "EventCell"
    private let eventImageView = UIImageView()
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()

    private var imageLoadToken: ImageLoadToken?
    private var currentImageURL: URL?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("Use programmatic init")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        if let url = currentImageURL, let token = imageLoadToken {
            ImageLoader.shared.cancelLoad(for: url, token: token)
        }

        imageLoadToken = nil
        currentImageURL = nil
        eventImageView.image = nil
        titleLabel.text = nil
        descriptionLabel.text = nil
    }

    private func setupUI() {
        selectionStyle = .none
        eventImageView.translatesAutoresizingMaskIntoConstraints = false
        eventImageView.contentMode = .scaleAspectFill
        eventImageView.clipsToBounds = true
        eventImageView.layer.cornerRadius = 10
        eventImageView.backgroundColor = .secondarySystemBackground

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.numberOfLines = 2

        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.font = .preferredFont(forTextStyle: .subheadline)
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.numberOfLines = 3

        contentView.addSubview(eventImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(descriptionLabel)

        NSLayoutConstraint.activate([
            eventImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            eventImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            eventImageView.widthAnchor.constraint(equalToConstant: 88),
            eventImageView.heightAnchor.constraint(equalToConstant: 88),
            eventImageView.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -12),
            titleLabel.leadingAnchor.constraint(equalTo: eventImageView.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            descriptionLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            descriptionLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    func configure(with event: Event) {
        titleLabel.text = event.name
        descriptionLabel.text = event.description
        eventImageView.image = nil
        guard let url = event.imageURL else {
            currentImageURL = nil
            imageLoadToken = nil 
            return
        }

        currentImageURL = url
        imageLoadToken = ImageLoader.shared.loadImage(from: url) { [weak self] image in
            guard let self else { return }
            guard self.currentImageURL == url else { return }
            self.eventImageView.image = image
        }
    }
}