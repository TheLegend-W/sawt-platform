/// Pure validators, kept separate so they can be unit-tested.
final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
final _usernamePattern = RegExp(r'^[a-z0-9_]{3,30}$');

bool isValidEmail(String v) => _emailPattern.hasMatch(v.trim());

bool isValidUsername(String v) => _usernamePattern.hasMatch(v.trim().toLowerCase());

bool isValidPassword(String v) => v.length >= 8;
