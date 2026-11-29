class CreateArSessionDto {
  final int? userId;
  final int productId;
  final int? durationSeconds;
  final String? action;

  const CreateArSessionDto({
    this.userId, required this.productId, this.durationSeconds, this.action,
  });

  Map<String, dynamic> toJson() => {
        'productId': productId,
        if (userId != null) 'userId': userId,
        if (durationSeconds != null) 'durationSeconds': durationSeconds,
        if (action != null) 'action': action,
      };
}