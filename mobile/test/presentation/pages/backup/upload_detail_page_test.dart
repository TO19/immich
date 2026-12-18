import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immich_mobile/pages/backup/upload_detail.page.dart';
import 'package:immich_mobile/providers/backup/backup.provider.dart';
import 'package:immich_mobile/providers/infrastructure/db.provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../../infrastructure/repository.mock.dart';
import '../../../widget_tester_extensions.dart';

void main() {
  const status = UploadStatus(
    taskId: '1234',
    filename: 'Camera/photo.jpg',
    progress: 0,
    fileSize: 0,
    networkSpeedAsString: '',
    isFailed: true,
    error: 'Asset not found on device',
  );

  for (final throws in [false, true]) {
    testWidgets('shows upload details when the local lookup ${throws ? 'throws' : 'returns null'}', (tester) async {
      final db = MockDrift();
      final assets = MockLocalAssetRepository();
      when(() => db.localAssetRepository).thenReturn(assets);
      when(() => assets.getById(status.taskId)).thenAnswer((_) async {
        if (throws) {
          throw StateError('Lookup failed');
        }
        return null;
      });

      await tester.pumpConsumerWidget(
        const FileDetailDialog(uploadStatus: status),
        overrides: [driftProvider.overrideWithValue(db)],
      );

      expect(find.text('photo.jpg'), findsOneWidget);
      expect(find.text(status.taskId), findsOneWidget);
      expect(find.text(status.error!), findsOneWidget);
      expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
      expect(find.text('File size:'), findsNothing);
    });
  }
}
