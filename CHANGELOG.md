## 0.1.0

- Initial release.
- Client components: `MouseClientService`, `ConnectionView`, `ConnectedView`, `ControlButton`.
- Server components: `MouseServerService`, `MouseController`, `StatusCard`, `ClientsCard`, `LogsCard`.
- TCP socket-based communication protocol.
- Windows mouse control via FFI (`user32.dll`).
- Touchpad gesture detection (pan, tap, two-finger scroll).
- Automatic reconnection with retry logic.
