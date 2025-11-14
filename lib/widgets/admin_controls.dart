import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/queue_provider.dart';
import '../models/queue_model.dart';

class AdminControls extends StatelessWidget {
  final QueueModel queue;

  const AdminControls({
    super.key,
    required this.queue,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildControlButton(
                  context,
                  'Call Next',
                  Icons.skip_next,
                  Colors.green,
                  queue.pendingTokens.isNotEmpty
                      ? () => _callNext(context)
                      : null,
                ),
                _buildControlButton(
                  context,
                  'Complete',
                  Icons.check_circle,
                  Colors.blue,
                  queue.currentToken > 0
                      ? () => _completeCurrent(context)
                      : null,
                ),
                _buildControlButton(
                  context,
                  queue.isActive ? 'Pause' : 'Resume',
                  queue.isActive ? Icons.pause : Icons.play_arrow,
                  queue.isActive ? Colors.orange : Colors.green,
                  () => _toggleQueue(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.info, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    'Current Token: ${queue.currentToken == 0 ? 'None' : queue.currentToken}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback? onPressed,
  ) {
    return Column(
      children: [
        FloatingActionButton(
          onPressed: onPressed,
          backgroundColor: onPressed != null ? color : Colors.grey,
          child: Icon(icon, color: Colors.white),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: onPressed != null ? color : Colors.grey,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Future<void> _callNext(BuildContext context) async {
    try {
      await context.read<QueueProvider>().callNextToken(queue.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Next token called successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to call next token: $e')),
      );
    }
  }

  Future<void> _completeCurrent(BuildContext context) async {
    try {
      await context.read<QueueProvider>().completeCurrentToken(queue.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Current token completed!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to complete token: $e')),
      );
    }
  }

  Future<void> _toggleQueue(BuildContext context) async {
    try {
      await context
          .read<QueueProvider>()
          .toggleQueueStatus(queue.id, !queue.isActive);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Queue ${queue.isActive ? 'paused' : 'resumed'}!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to toggle queue: $e')),
      );
    }
  }
}
