/// Keeps a value that must read left to right, such as `12.4 MB`, in its own
/// order inside a sentence written right to left.
///
/// The isolate marks are invisible; without them the Arabic layout moves the
/// unit in front of the number and `12.4 MB` reads `MB 12.4`.
String isolateLtr(String value) => '\u2066$value\u2069';
