import UIKit

final class ImageLoader {
    static let shared = ImageLoader()
    private let cache = NSCache<NSURL, UIImage>()
    private var inFlight: [URL: InFlightRequest] = [:]
    private let lock = NSLock()
    private let session: URLSession
    private init(session: URLSession = .shared) {
        self.session = session
    }

    @discardableResult
    func loadImage(from url: URL, completion: @escaping (UIImage?) -> Void) -> ImageLoadToken {
        let token = ImageLoadToken()
        let nsURL = url as NSURL
        if let cached = cache.object(forKey: nsURL) {
            DispatchQueue.main.async {
                completion(cached)
            }
            return token
        }

        lock.lock()
        defer { lock.unlock() }

        if var existing = inFlight[url] {
            existing.subscribers[token.id] = completion
            inFlight[url] = existing
            return token
        }

        var request = InFlightRequest()
        request.subscribers[token.id] = completion

        let task = session.dataTask(with: url) { [weak self] data, _, _ in
            guard let self else { return }
            let image: UIImage? = {
                 guard let data else { return nil }
                 return UIImage(data: data)
            }()
            if let image {
                self.cache.setObject(image, forKey: nsURL)
            }
            self.lock.lock()
            let subscribers = self.inFlight[url]?.subscribers ?? [:]
            self.inFlight[url] = nil
            self.lock.unlock()
            DispatchQueue.main.async {
                for (_, callback) in subscribers {
                    callback(image)
                }
            }
        }
        request.task = task
        inFlight[url] = request
        task.resume()
        return token
    }

    func cancelLoad(for url: URL, token: ImageLoadToken) {
        lock.lock()
        defer { lock.unlock() }

        guard var request = inFlight[url] else { return }

        request.subscribers[token.id] = nil

        if request.subscribers.isEmpty {
            request.task?.cancel()
            inFlight[url] = nil
        } else {
            inFlight[url] = request
        }
    }

    func clearCache() {
        cache.removeAllObjects()
    }
}

private struct InFlightRequest {
    var task: URLSessionDataTask?
    var subscribers: [UUID: (UIImage?) -> Void] = [:]
}