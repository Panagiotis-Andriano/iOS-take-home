# Events List iOS app

This is a simple iOS application that fetces and displays a list of events from a remote API.

## How to run the app

### Requirements
- macOS
- Xcode
  
### Steps
1. Clone the repository
    git clone <repository-url>
2. Open the application in Xcode
   - Open the .xcodeproj file
3. Select an iOS Simulator
4. Press Run

## Assumptions

- The events endpoint is accessed via a POST request, as described in the task
- The API response format is not guaranteed to be stable, so the decoding layer is defensive:
- AN empty events list is treated as a valid state and displayed as an empty screen, not as an error
- Image URLs may be missing or invalid. In that case, events are displayed without an image

## Architecture & Approach

The application follows a simple MVVM-style architecture with clear seperation of responsibilities:

1. Networking layer
  - EventsAPI is responsible for:
    - Building the request
    - Executing it through an abstract HTTPClient
    - Decoding the response into Data Transfer Objects
  - URLSessionHTTPClient is a concrete implementation of HTTPClient using URLSession
  - Request and response models (EventsListRequest, EventDTO, EventsListResponseDTO) are isolated from the UI
2. Domain models
   - The app uses a clean Event model for the UI layer
   - Data Transfer Objects are converted to domain models via explicit mapping (toDomain()), ensuring:
     - No optionals leak into the UI
     - Safe fallback values are applied when data is missing
3. ViewModel
   - EventsViewModel coordinates the screen logic:
     - Triggers data loading
     - Translates results into a set of UI states (loading, loaded, empty, error)
     - Exposes state changes via a callback to the ViewCOntroller
4. UI layer (UIKit)
   - EventsViewController is responsible only for:
     - Setting up views
     - Binding to the ViewModel
     - Rendering UI based on the current screen state
   - UITableView is used to display events
   - Customviews (EmptyState, ErrorStateView) handle empty and error states
   - EventCell is implemented programmatically and handles async image loading safely
5. Image loading
   - A lightweight ImageLoader utility:
     - Caches images in memory
     - Deduplicates in-flight requests
     - Supports cancellation to avoid incorrect images due to cell reuse

