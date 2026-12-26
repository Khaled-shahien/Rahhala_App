import 'package:flutter/widgets.dart';

/// Takes the focus out of the field itself, not only out of its page: the page
/// would give it back, and open the keyboard, after the next dialog.
void closeKeyboard() => FocusManager.instance.primaryFocus?.unfocus();
