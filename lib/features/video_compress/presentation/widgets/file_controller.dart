/// Opens a video from a path where there is a file system.
library;

export 'file_controller_stub.dart'
    if (dart.library.io) 'file_controller_io.dart';
