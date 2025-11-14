import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/queue_provider.dart';
import '../../models/token_model.dart';
import '../../models/queue_model.dart';
import '../../widgets/token_card.dart';
import '../../widgets/queue_selector.dart';

class TokenScreen extends StatefulWidget {
  const TokenScreen({super.key});

  @override
  State<TokenScreen> createState() => _TokenScreenState();
}

class _TokenScreenState extends State<TokenScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final queueProvider = context.watch<QueueProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Token'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authProvider.signOut(),
          ),
        ],
      ),
      body: StreamBuilder<List<QueueModel>>(
        stream: queueProvider.getQueues(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final queues = snapshot.data!;

          return Column(
            children: [
              QueueSelector(
                queues: queues,
                onQueueSelected: (queue) =>
                    queueProvider.setCurrentQueue(queue),
              ),
              Expanded(
                child: queueProvider.currentQueue == null
                    ? const Center(
                        child: Text('Please select a queue to get a token'),
                      )
                    : StreamBuilder<TokenModel?>(
                        stream: queueProvider.getUserToken(
                          authProvider.user!.uid,
                          queueProvider.currentQueue!.id,
                        ),
                        builder: (context, tokenSnapshot) {
                          if (tokenSnapshot.hasError) {
                            return Center(
                                child: Text('Error: ${tokenSnapshot.error}'));
                          }

                          final token = tokenSnapshot.data;

                          return token == null
                              ? Center(
                                  child: ScaleTransition(
                                    scale: _scaleAnimation,
                                    child: ElevatedButton.icon(
                                      onPressed: () => _generateToken(context),
                                      icon: const Icon(Icons.add),
                                      label: const Text('Get Token'),
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 32,
                                          vertical: 16,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              : StreamBuilder<QueueModel?>(
                                  stream: queueProvider
                                      .getQueue(queueProvider.currentQueue!.id),
                                  builder: (context, queueSnapshot) {
                                    if (!queueSnapshot.hasData) {
                                      return const Center(
                                          child: CircularProgressIndicator());
                                    }

                                    final queue = queueSnapshot.data!;
                                    return TokenCard(
                                      token: token,
                                      queue: queue,
                                    );
                                  },
                                );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _generateToken(BuildContext context) async {
    final queueProvider = context.read<QueueProvider>();
    final authProvider = context.read<AuthProvider>();

    final token = await queueProvider.generateToken(
      authProvider.user!.uid,
      queueProvider.currentQueue!.id,
    );

    if (token != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('Token ${token.tokenNumber} generated successfully!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to generate token')),
      );
    }
  }
}
