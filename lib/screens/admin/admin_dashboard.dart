import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/queue_provider.dart';
import '../../models/queue_model.dart';
import '../../widgets/queue_card.dart';
import '../../widgets/admin_controls.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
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
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authProvider.signOut(),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: StreamBuilder<List<QueueModel>>(
          stream: queueProvider.getQueues(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final queues = snapshot.data!
                .where((queue) => queue.adminId == authProvider.user!.uid)
                .toList();

            if (queues.isEmpty) {
              return const Center(
                child: Text('No queues found. Create a queue to get started.'),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: queues.length,
              itemBuilder: (context, index) {
                final queue = queues[index];
                return Column(
                  children: [
                    QueueCard(queue: queue),
                    const SizedBox(height: 16),
                    AdminControls(queue: queue),
                    const SizedBox(height: 24),
                  ],
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateQueueDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showCreateQueueDialog(BuildContext context) async {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final processingTimeController = TextEditingController(text: '5');

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Queue'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Queue Name'),
            ),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            TextField(
              controller: processingTimeController,
              decoration:
                  const InputDecoration(labelText: 'Avg Processing Time (min)'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => _createQueue(
              context,
              nameController.text,
              descriptionController.text,
              int.tryParse(processingTimeController.text) ?? 5,
            ),
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  Future<void> _createQueue(BuildContext context, String name,
      String description, int processingTime) async {
    if (name.isEmpty) return;

    try {
      final authProvider = context.read<AuthProvider>();
      final queueRef = await context
          .read<QueueProvider>()
          .firestore
          .collection('queues')
          .add({
        'name': name,
        'description': description,
        'adminId': authProvider.user!.uid,
        'currentToken': 0,
        'pendingTokens': [],
        'isActive': true,
        'avgProcessingTime': processingTime,
        'createdAt': DateTime.now(),
      });

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Queue created successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create queue: $e')),
      );
    }
  }
}
