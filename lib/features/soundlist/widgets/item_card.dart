import 'package:flutter/material.dart';

import '../../shared/audio_status.dart';

class ItemCard extends StatelessWidget {
  final String audioName;
  final DateTime? createdAt;
  final AudioStatus? status;

  // Callbacks for status actions:
  // - onResultPressed: called when status == completed and user taps the button
  // - onStartPressed: called when status == pending and user taps the button
  final VoidCallback? onResultPressed;
  final VoidCallback? onStartPressed;

  const ItemCard({
    super.key,
    required this.audioName,
    required this.createdAt,
    this.status,
    this.onResultPressed,
    this.onStartPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // audioName: force single line with ellipsis
            Text(
              audioName,
              style: const TextStyle(fontSize: 20),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            // createdAt and status button on the same row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    createdAt != null
                        ? 'Created at: ${createdAt!.toLocal().toString().split('.').first}'
                        : '',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: 12),
                // Show button only when status is non-null
                if (status != null)
                  Builder(
                    builder: (context) {
                      switch (status!) {
                        case AudioStatus.completed:
                          return ElevatedButton(
                            onPressed: onResultPressed,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                            child: const Text('결과 확인'),
                          );
                        case AudioStatus.pending:
                          return ElevatedButton(
                            onPressed: onStartPressed,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                            child: const Text('추론 시작'),
                          );
                        case AudioStatus.processing:
                          return ElevatedButton(
                            onPressed: null,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                            child: const Text('처리중'),
                          );
                      }
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
