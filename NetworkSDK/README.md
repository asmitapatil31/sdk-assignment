# 📦 NetworkSDK Documentation

`NetworkSDK` is a modular, professional networking library for iOS and macOS, designed to handle secure authentication and real-time messaging with ease.

---

## 🛠 Installation

### Swift Package Manager (SPM)
1.  In Xcode, go to **File > Add Packages...**
2.  Enter the repository URL: `https://github.com/asmitapatil31/sdk-assignment.git`
3.  Select the version or branch.

*For local development:*
Drag the `NetworkSDK` folder into your Xcode project's file navigator.

---

## ⚙️ Configuration

Initialize the SDK using a `SDKConfiguration` to define how the library should interact with your storage and UI.

```swift
import NetworkSDK

let config = SDKConfiguration(
    baseURL: URL(string: "https://api.myapp.com/v1")!,
    isRememberMeEnabled: { 
        return UserDefaults.standard.bool(forKey: "keepMeLoggedIn") 
    },
    tokenProvider: {
        return await KeychainManager.shared.getToken()
    },
    onUnauthorized: {
        // Trigger Logout UI/Alert
    },
    onTokenRefreshed: { response in
        // Save new Access Token
        KeychainManager.shared.save(token: response.accessToken)
    }
)

let sdk = NetworkSDK(configuration: config)
```

---

## 🔐 Authentication API

### `login(userName:password:)`
Validates user credentials and returns a session token.

**Code Example:**
```swift
let response = try await sdk.authRepository.login(
    userName: "john_doe", 
    password: "password123"
)
```

**Sample Request (JSON):**
```json
{
  "username": "john_doe",
  "password": "password123"
}
```

**Sample Response (JSON):**
```json
{
  "access_token": "am9obl9kb2UuMTcxMzM5MTMzMg==",
  "user_id": "user_abc"
}
```

---

## 💬 Messaging API

### `fetchMessages(userId:)`
Retrieves the message history for a specific user.

**Code Example:**
```swift
let messages = try await sdk.messageRepository.fetchMessages(userId: "user_abc")
```

**Sample Request:**
`GET /messages?userId=user_abc`

**Sample Response (JSON):**
```json
[
  {
    "id": "1",
    "to": "divaj_rout",
    "isSender": false,
    "message": "Hi....Good Morning",
    "attachment_url": null,
    "timestamp": "2024-04-16T10:00:00Z"
  }
]
```

---

### `sendMessage(to:message:attachmentUrl:)`
Dispatches a new message to a recipient.

**Code Example:**
```swift
let sentMessage = try await sdk.messageRepository.sendMessage(
    to: "user_xyz",
    message: "Hello!",
    attachmentUrl: nil
)
```

**Sample Request (JSON):**
```json
{
  "to": "user_xyz",
  "message": "Hello!",
  "attachment_url": null
}
```

**Sample Response (JSON):**
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "to": "user_xyz",
  "isSender": true,
  "message": "Hello!",
  "attachment_url": null,
  "timestamp": "2024-04-18T10:00:00Z"
}
```

---

## 🏗 Modular Architecture

The SDK is built with a decoupled architecture to ensure testability and maintainability:
- **Core**: Initialization logic and global state management.
- **Networking**: The `NetworkClient` handles the heavy lifting of HTTP requests, retries, and error handling.
- **Interceptors**: 
  - `AuthInterceptor`: Dynamically injects credentials into every request.
  - `LoggingInterceptor`: Provides real-time visibility into network traffic.
- **Repositories**: Standardized interfaces for Auth and Messaging features.

---

## 🛠 Advanced Features: Automatic Token Refresh

`NetworkSDK` features a robust "Silent Refresh" mechanism to maintain active sessions without user interruption:
1. **Detection**: The SDK monitors for `401 Unauthorized` responses.
2. **Interception**: It automatically pauses the outgoing request queue.
3. **Recovery**: It attempts to refresh the access token using the internal `refreshHandler`.
4. **Resumption**: Upon success, it re-signs the original request with the new token and retries it automatically.

---

## 📂 Resource Locations & Mock Data

The SDK uses local JSON files to simulate backend responses. These are located within the package resources:
- **Users**: `Sources/NetworkSDK/Resources/users.json` (Valid login credentials)
- **Messages**: `Sources/NetworkSDK/Resources/messages.json` (Sample conversation data)

---

## ⚠️ Error Handling

The SDK uses the `SDKError` enum for granular error management:

- `.invalidURL`: The request URL could not be constructed.
- `.unauthorized`: The session is missing or invalid.
- `.sessionExpired`: The token is expired and requires a refresh effort.
- `.serverError(code)`: Non-200 HTTP response codes from the server.
- `.decodingError`: Unexpected API response format.

---

## 📄 License
Copyright © 2026. All rights reserved. Professional Messaging SDK Demonstration.
