# 📱 Messaging App - End-to-End iOS Documentation

Welcome to the comprehensive documentation for the **Messaging App** project. This guide provides an in-depth look at the architecture, implementation details, and usage patterns of the system.

---

## 🏗 Architecture & Design

The project is built with a strictly modular architecture, separating the core business logic and networking into a standalone SDK, while the UI layer focuses on state management and user experience.

### Layered Architecture
*   **Application Layer (`sdkassignmentApp`)**: Built with SwiftUI and MVVM. It handles the UI, user interactions, and high-level orchestration.
*   **Networking Layer (`NetworkSDK`)**: A modular Swift Package that encapsulates all API communications, authentication interceptors, and error handling.
*   **Data Layer (Mock Backend)**: A JSON-driven mock repository that simulates real-world API responses locally.

```mermaid
graph TD
    UI[SwiftUI Views] --> VM[ViewModels]
    VM --> SDK[NetworkSDK Facade]
    SDK --> Auth[Auth Repository]
    SDK --> Msg[Message Repository]
    Auth --> NC[NetworkClient]
    Msg --> NC
    NC --> Inter[Interceptors: Auth, Logging]
    Inter --> Mock[Mock Backend - JSON Data]
```

---

## 🚀 Getting Started

Follow these steps to get the project up and running on your local machine.

### 1. Installation & Setup
Currently, the project is configured for local development. When the project is moved to a Git repository, you can clone it using:

```bash
git clone https://github.com/asmitapatil31/sdk-assignment.git
cd sdk-assignment
```

### 2. Opening the Project
1.  Navigate to the project root directory.
2.  Double-click `sdkassignment.xcodeproj` to open the project in Xcode.
3.  **Important**: Wait for Xcode to automatically resolve the local `NetworkSDK` package dependency. You can monitor this in the Xcode top status bar.

### 3. Build & Run
1.  Select the **sdkassignment** scheme from the Xcode toolbar.
2.  Choose a simulator (e.g., iPhone 15 Pro) or a connected physical device.
3.  Press `Cmd + R` or click the **Play** button to build and run the application.

---

## ⚙️ SDK Access & Initialization

To use the SDK, you must first initialize it with a `SDKConfiguration` object. this allowed you to customize the behavior of the network client without touching the SDK's internal code.

### Initialization Example
```swift
import NetworkSDK

let configuration = SDKConfiguration(
    baseURL: URL(string: "https://api.example.com/v1")!,
    isRememberMeEnabled: { UserDefaults.standard.bool(forKey: "keepMeLoggedIn") },
    tokenProvider: { 
        // Provide the current token from your app's secure storage
        return KeychainManager.get(for: "access_token") 
    },
    onUnauthorized: {
        // Triggered when refresh fails or session is invalid
        handleLogout()
    },
    onTokenRefreshed: { response in
        // Save the new token received from an automatic refresh cycle
        saveTokens(response.accessToken, response.userId)
    },
    tokenExpiry: 3600 // Optional: Set custom expiry for testing (default 1 hour)
)

let networkSDK = NetworkSDK(configuration: configuration)
```

---

## 🔐 Authentication Flow (Deep Dive)

The Authentication module manages user identity and sessions. It uses a secure "Silent Refresh" mechanism to keep users logged in across sessions.

### 1. User Login
Users can authenticate by passing their credentials to the `AuthRepository`. The parameters should match the ones found in the project's mock data.

**Example Usage:**
```swift
do {
    // Parameters: username and password
    // Use values from: NetworkSDK/Sources/NetworkSDK/Resources/users.json
    let response = try await networkSDK.authRepository.login(
        userName: "john_doe", 
        password: "password123"
    )
    
    print("Logged in as: \(response.fullName)")
    print("Access Token: \(response.accessToken)")
} catch {
    print("Login Failed: \(error.localizedDescription)")
}
```

### 2. Parameter Examples (from `users.json`)
You can test the login functionality using these predefined credentials stored in the project:

| Username    | Password        | Full Name | User ID    |
|-------------|-----------------|-----------|------------|
| `john_doe`  | `password123`   | John Doe  | `user_abc` |
| `admin`     | `1234`          | admin     | `user_1234`|
| `jesica_p`  | `securepassword`| jesica    | `user_123` |

### 3. Session Persistence
Once logged in, the app stores the `accessToken` and `userId` in the iOS **Keychain**. This ensures that the user remains authenticated even after the app is closed and reopened.

---

## ✉️ Messaging Flow (Deep Dive)

The Messaging module handles fetching historical data and sending new messages. It relies on the authenticated session established in the previous step.

### 1. Fetching Conversation History
The `fetchMessages` request requires the current user's ID. The SDK automatically appends the authentication token behind the scenes.

**Example Usage:**
```swift
do {
    // Parameter: Current User ID (e.g., "user_abc")
    let messages = try await networkSDK.messageRepository.fetchMessages(userId: "user_abc")
    for message in messages {
        print("[\(message.senderName)]: \(message.text)")
    }
} catch {
    print("Fetch Failed: \(error.localizedDescription)")
}
```

### 2. Sending a New Message
When sending a message, you provide the recipient's ID, the text content, and an optional attachment.

**Example Usage:**
```swift
do {
    // Parameters: recipientId, text, attachmentUrl (optional)
    let sentMessage = try await networkSDK.messageRepository.sendMessage(
        to: "user_xyz",
        message: "Hello, this is a test message!",
        attachmentUrl: nil
    )
    print("Message sent successfully with ID: \(sentMessage.id)")
} catch {
    print("Send Failed: \(error.localizedDescription)")
}
```

---

## 🔄 Technical Workflow: The Request Lifecycle

Understanding how a single request travels through the system is crucial for debugging and extending the project.

1.  **Request Initiation**: A Repository (e.g., `MessageRepository`) creates a request.
2.  **Interceptor Chain**:
    *   `AuthInterceptor`: The SDK calls the `tokenProvider` closure you defined during initialization to fetch the latest token and injects it into the `Authorization` header.
    *   `LoggingInterceptor`: Prints the URL, Headers, and Body to the console for monitoring.
3.  **Execution & Error Handling**:
    *   The `NetworkClient` executes the request using `URLSession`.
    *   If a **401 Unauthorized** error is received, the client pauses the execution.
4.  **Silent Refresh Recovery**:
    *   The `NetworkClient` calls the SDK's internal `refreshHandler`.
    *   The `AuthRepository` fetches a new token using the existing session data.
    *   If successful, the new token is passed back, injected into the original request, and the request is **retried automatically**.
5.  **Completion**: The final response (or terminal error) is returned to the original caller.

---

## 📂 Resource Locations & Mock Data

All data in this project is local, stored in the following JSON files within the `NetworkSDK` package:

*   **User Directory**: `NetworkSDK/Sources/NetworkSDK/Resources/users.json` – *Contains valid login credentials and profiles.*
*   **Message Archive**: `NetworkSDK/Sources/NetworkSDK/Resources/messages.json` – *Contains conversation history.*

---

## 🧪 Testing Scenarios

*   **Test Auto-Refresh**: Set `tokenExpiry` in `SDKConfiguration` to a low value (e.g., `10` seconds). Log in, wait 10 seconds, then try fetching messages. Observe the logs to see the silent `/refresh` call follow by the successful message fetch.
*   **Test Session Expiry**: Disable "Remember Me" or simulate a refresh failure to see the app trigger the `onUnauthorized` callback and redirect to the login screen.

---

**Copyright © 2026. All rights reserved. Built for professional iOS demonstration.**
