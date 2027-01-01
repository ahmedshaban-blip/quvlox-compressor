import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/core/files/unique_name.dart';

void main() {
  test('a free name is used as it is', () {
    expect(
      uniqueName(
        base: 'holiday-compressed',
        extension: 'mp4',
        exists: (String _) => false,
      ),
      'holiday-compressed.mp4',
    );
  });

  test('a name already on disk becomes the next number', () {
    final Set<String> taken = <String>{'holiday-compressed.mp4'};
    expect(
      uniqueName(
        base: 'holiday-compressed',
        extension: 'mp4',
        exists: taken.contains,
      ),
      'holiday-compressed-2.mp4',
    );
  });

  test('and keeps counting when the second is taken too', () {
    final Set<String> taken = <String>{
      'a-compressed.mp4',
      'a-compressed-2.mp4',
      'a-compressed-3.mp4',
    };
    expect(
      uniqueName(
        base: 'a-compressed',
        extension: 'mp4',
        exists: taken.contains,
      ),
      'a-compressed-4.mp4',
    );
  });
}
