import 'package:flutter/material.dart';
import '../models/token_model.dart';
import '../models/queue_model.dart';

class TokenCard extends StatelessWidget {
  final TokenModel token;
  final QueueModel queue;

  const TokenCard({
    super.key,
    required this.token,
    required this.queue,
  });

  @override
  Widget build(BuildContext context) {
    final position = queue.pendingTokens.indexOf(token.tokenNumber) + 1;
    final eta = queue.calculateETA(token.tokenNumber);

    return Card(
      elevation: 8,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _getCardColors(token.status),
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _getStatusIcon(token.status),
                  size: 48,
                  color: Colors.white,
                ),
                const SizedBox(width: 16),
                Text(
                  'Token ${token.tokenNumber}',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildInfoRow('Status', _getStatusText(token.status)),
            _buildInfoRow('Queue', queue.name),
            if (token.status == 'pending') ...[
              _buildInfoRow('Your Position', position.toString()),
              _buildInfoRow('Estimated Time', '${eta} min'),
            ],
            if (token.status == 'called') ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.notifications_active, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'It\'s your turn!',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (token.status == 'completed') ...[
              _buildInfoRow(
                  'Completed At', _formatDateTime(token.completedAt!)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _getCardColors(String status) {
    switch (status) {
      case 'pending':
        return [Colors.orange.shade400, Colors.orange.shade600];
      case 'called':
        return [Colors.green.shade400, Colors.green.shade600];
      case 'completed':
        return [Colors.blue.shade400, Colors.blue.shade600];
      default:
        return [Colors.grey.shade400, Colors.grey.shade600];
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.access_time;
      case 'called':
        return Icons.call;
      case 'completed':
        return Icons.check_circle;
      default:
        return Icons.help;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'Waiting';
      case 'called':
        return 'Called';
      case 'completed':
        return 'Completed';
      default:
        return 'Unknown';
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
