import 'package:flutter/material.dart';
import '../models/poll.dart';

class PollWidget extends StatelessWidget {
  final Poll poll;
  final void Function(String optionId)? onVote;

  const PollWidget({super.key, required this.poll, this.onVote});

  int get _totalVotes =>
      poll.results.values.fold(0, (acc, v) => acc + v);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    poll.question,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (!poll.isOpen)
                  const Chip(label: Text('Closed'), padding: EdgeInsets.zero),
              ],
            ),
            const SizedBox(height: 12),
            ...poll.options.map((option) {
              final votes = poll.results[option.optionId] ?? 0;
              final total = _totalVotes;
              final percent = total == 0 ? 0.0 : votes / total;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GestureDetector(
                  onTap: poll.isOpen ? () => onVote?.call(option.optionId) : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(option.text),
                          Text('$votes votes'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: percent,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ),
              );
            }),
            Text(
              '$_totalVotes total votes',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
