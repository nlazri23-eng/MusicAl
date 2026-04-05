class PollOption {
  final String optionId;
  final String text;

  const PollOption({required this.optionId, required this.text});

  Map<String, dynamic> toJson() => {'optionId': optionId, 'text': text};

  factory PollOption.fromJson(Map<String, dynamic> json) => PollOption(
        optionId: json['optionId'] as String,
        text: json['text'] as String,
      );
}

class Poll {
  final String pollId;
  final String roomId;
  final String question;
  final List<PollOption> options;
  // key: optionId, value: vote count
  final Map<String, int> results;
  final bool isOpen;
  final DateTime createdAt;

  const Poll({
    required this.pollId,
    required this.roomId,
    required this.question,
    required this.options,
    this.results = const {},
    this.isOpen = true,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'pollId': pollId,
        'roomId': roomId,
        'question': question,
        'options': options.map((o) => o.toJson()).toList(),
        'results': results,
        'isOpen': isOpen,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Poll.fromJson(Map<String, dynamic> json) => Poll(
        pollId: json['pollId'] as String,
        roomId: json['roomId'] as String,
        question: json['question'] as String,
        options: (json['options'] as List<dynamic>)
            .map((e) => PollOption.fromJson(e as Map<String, dynamic>))
            .toList(),
        results: Map<String, int>.from(json['results'] ?? {}),
        isOpen: json['isOpen'] as bool? ?? true,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
