//
//  RemoteImage.swift
//  Meikade
//
//  Created by Armin on 12/26/26.
//

import SwiftUI

struct RemoteImage<Content: View, Placeholder: View>: View {
    let url: URL?
    @ViewBuilder var content: (Image) -> Content
    @ViewBuilder var placeholder: () -> Placeholder

    @State private var loaded: LoadedImage? = nil

    private struct LoadedImage {
        let url: URL
        let image: UXImage
    }

    private var image: UXImage? {
        guard let url else { return nil }
        if let loaded, loaded.url == url { return loaded.image }
        return RemoteImageLoader.shared.imageInMemory(for: url)
    }

    var body: some View {
        ZStack {
            if let image {
                content(Image(platformImage: image))
            } else {
                placeholder()
            }
        }
        .task(id: url) {
            guard let url, let image = await RemoteImageLoader.shared.image(for: url) else { return }
            loaded = LoadedImage(url: url, image: image)
        }
    }
}

@MainActor
final class RemoteImageLoader {
    static let shared = RemoteImageLoader()

    private let memory = NSCache<NSURL, UXImage>()
    private let disk = URLCache(
        memoryCapacity: 0,
        diskCapacity: 100 * 1024 * 1024,
        directory: .cachesDirectory.appending(path: "RemoteImages")
    )
    private let session: URLSession
    private var downloads: [URL: Task<Data, Error>] = [:]
    private let retryDelays: [Duration] = [.seconds(2), .seconds(4), .seconds(8), .seconds(15), .seconds(30)]

    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = nil
        session = URLSession(configuration: configuration)
        memory.countLimit = 500
    }

    func imageInMemory(for url: URL) -> UXImage? {
        memory.object(forKey: url as NSURL)
    }

    func image(for url: URL) async -> UXImage? {
        if let image = imageInMemory(for: url) { return image }
        if let image = await imageOnDisk(for: url) { return image }

        do {
            try await Task.sleep(for: .milliseconds(150))
            for delay in retryDelays {
                do {
                    return try await download(url)
                } catch let error as RequestError where !error.isWorthRetrying {
                    return nil
                } catch {
                    try await Task.sleep(for: delay)
                }
            }
            return try await download(url)
        } catch {
            return nil
        }
    }

    private func imageOnDisk(for url: URL) async -> UXImage? {
        let disk = disk
        let data = await Task.detached {
            disk.cachedResponse(for: URLRequest(url: url))?.data
        }.value
        guard let data, let image = UXImage(data: data) else { return nil }
        memory.setObject(image, forKey: url as NSURL)
        return image
    }

    private func download(_ url: URL) async throws -> UXImage {
        if let image = imageInMemory(for: url) { return image }

        let task = downloads[url] ?? Task { [session, disk] in
            defer { downloads[url] = nil }
            let request = URLRequest(url: url)
            let (data, response) = try await session.data(for: request)
            guard let response = response as? HTTPURLResponse else { throw RequestError.noResponse }
            guard response.statusCode == 200 else {
                throw RequestError.unexpectedStatusCode(response.statusCode)
            }
            guard UXImage(data: data) != nil else { throw RequestError.decode }
            disk.storeCachedResponse(CachedURLResponse(response: response, data: data), for: request)
            return data
        }
        downloads[url] = task

        guard let image = UXImage(data: try await task.value) else { throw RequestError.decode }
        memory.setObject(image, forKey: url as NSURL)
        return image
    }
}

private extension RequestError {
    var isWorthRetrying: Bool {
        switch self {
        case .unexpectedStatusCode(let code):
            code == 429 || code >= 500
        case .noResponse:
            true
        default:
            false
        }
    }
}

private extension Image {
    init(platformImage: UXImage) {
        #if canImport(AppKit)
        self.init(nsImage: platformImage)
        #else
        self.init(uiImage: platformImage)
        #endif
    }
}
