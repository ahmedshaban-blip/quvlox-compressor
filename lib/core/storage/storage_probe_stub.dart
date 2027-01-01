/// The browser hands downloads to the operating system, which does its own
/// space check, so there is nothing to ask here.
Future<int?> freeBytes() async => null;
