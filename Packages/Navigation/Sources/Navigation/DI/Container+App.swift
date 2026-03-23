import Factory
import Networking

public extension Container {
    // Registered at app launch — singleton ensures single URLSession reuse
    var networkService: Factory<NetworkServiceProtocol> {
        self { NetworkService() }.singleton
    }
}
