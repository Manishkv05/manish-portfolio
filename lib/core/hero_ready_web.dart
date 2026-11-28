import 'dart:js_interop';

// Defined in web/index.html.
@JS('portfolioHeroReady')
external JSFunction? get _hook;

@JS('portfolioHeroReady')
external void _callHook();

void notifyHeroReady() {
  if (_hook != null) _callHook();
}
