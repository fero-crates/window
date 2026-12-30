# window

Cross-platform native window creation, event polling, and raw graphics surface handles for Fero — written in pure Fero with zero third-party dependencies.

## Features

- **Native OS backends**:
  - **macOS**: Native `AppKit` (`NSWindow` + `NSView` + dynamic `NSWindowDelegate`) with an attached `CAMetalLayer` ready for `gpu::Surface`.
  - **Linux**: Dynamic X11 (`libX11.so.6`) and pure Wayland (`libwayland-client.so.0` + `xdg-shell` `xdg_wm_base` / `xdg_surface` / `xdg_toplevel`).
  - **Windows**: Native Win32 (`user32` / `kernel32`).
  - **Web (`js-wasm32`)**: Browser HTML `<canvas>` via `std::js` with Pointer Lock support.
- **Game & app input**: Non-blocking `poll_events()`, blocking `wait_event()`, keyboard/mouse/scroll (`ScrollUnit::Line` vs `ScrollUnit::Pixel`)/trackpad pinch (`PinchGesture`)/focus/resize events, display safe-area insets (`safe_area_insets` / `SafeAreaInsets` for notches and display cutouts), typed text for the active keyboard layout (`CharInput`, on Linux through the X input method or `libxkbcommon`), cursor visibility, cursor grab (`set_cursor_grab`), raw relative `MouseMotion`, system clipboard (`Clipboard::get_text`/`Clipboard::set_text`), file drag-and-drop (`HoveredFile`/`DroppedFile`), IME composition (`ImeEvent`, `set_ime_allowed`, `set_ime_cursor_area`), and native gamepads (`GamepadState::connected` via GameController / XInput / Linux `/dev/input/js*` / Web Gamepad API).
- **Decoupled graphics integration**: Exposes `RawWindowHandle` (`AppKit`, `Xlib`, `Wayland`, `Win32`, `WebCanvas`) for zero-coupling integration with `gpu`.

## Quick Start

```fero
use window::{Event, Window, WindowAttributes};

fn main() -> window::WindowResult<()> {
    let attrs = WindowAttributes::default()
        .with_title("Hello Fero")
        .with_inner_size(800, 600);
    let mut win = Window::new(attrs)?;

    while let Some(event) = win.wait_event() {
        if matches!(event, Event::CloseRequested) {
            break;
        }
    }
    Ok(())
}
```

`CloseRequested` closes the window unless the program calls `cancel_close()`, for example to ask whether changes are to be saved.

Each window has its own events: windows of one program can be polled in any order.

On Wayland the desktop decides about window decorations, and a window is visible from its first frame on (`set_visible` does nothing).

## Examples

Run the basic window & input event loop example:

```sh
fero run --example basic
```

## Feature Flags

- `x11` *(default)*: Dynamic Linux X11 backend (`libX11.so.6`).
- `wayland` *(default)*: Pure Linux Wayland `xdg-shell` backend (`libwayland-client.so.0`).
- `gamepad` *(default)*: Native gamepad polling (`GameController` / `XInput` / `/dev/input/js*` / Web Gamepad API).

## License

MIT
