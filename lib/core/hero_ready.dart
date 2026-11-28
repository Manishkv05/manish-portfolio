/// Tells the HTML loading screen that the hero is ready to be seen.
/// Does nothing outside the web.
library;

export 'hero_ready_stub.dart'
    if (dart.library.js_interop) 'hero_ready_web.dart';
