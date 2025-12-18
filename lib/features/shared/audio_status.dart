enum AudioStatus { pending, processing, completed }

AudioStatus audioStatusFrom(dynamic value) {
  final s = value.toString().trim().toLowerCase();
  switch (s) {
    case 'pending':
      return AudioStatus.pending;
    case 'processing':
      return AudioStatus.processing;
    case 'completed':
      return AudioStatus.completed;
    default:
      return AudioStatus.pending;
  }
}

String audioStatusToString(AudioStatus status) {
  switch (status) {
    case AudioStatus.pending:
      return 'pending';
    case AudioStatus.processing:
      return 'processing';
    case AudioStatus.completed:
      return 'completed';
  }
}
