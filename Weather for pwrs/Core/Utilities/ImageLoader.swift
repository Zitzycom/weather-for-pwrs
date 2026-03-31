import UIKit

final class ImageLoader {
    private let cache = NSCache<NSURL, UIImage>()
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func load(from url: URL?, into imageView: UIImageView, placeholder: UIImage? = nil) {
        imageView.image = placeholder
        guard let url else { return }

        if let cached = cache.object(forKey: url as NSURL) {
            imageView.image = cached
            return
        }

        Task.detached { [weak imageView, session, cache] in
            do {
                let (data, _) = try await session.data(from: url)
                guard let image = UIImage(data: data) else { return }
                cache.setObject(image, forKey: url as NSURL)
                await Self.apply(image, to: imageView)
            } catch {
                return
            }
        }
    }

    @MainActor
    private static func apply(_ image: UIImage, to imageView: UIImageView?) {
        imageView?.image = image
    }
}
