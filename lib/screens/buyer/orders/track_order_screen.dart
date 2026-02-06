import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TrackOrderScreen extends StatefulWidget {
  final String orderItemId;

  const TrackOrderScreen({super.key, required this.orderItemId});

  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  String status = 'placed';
  DateTime createdAt = DateTime.now();

  static const List<String> _steps = [
    'placed',
    'confirmed',
    'ofd',
    'delivered',
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fetchStatus();
  }

  Future<void> _fetchStatus() async {
    final res = await Supabase.instance.client
        .from('order_items')
        .select('status, created_at')
        .eq('id', widget.orderItemId)
        .single();

    if (!mounted) return;

    setState(() {
      status = res['status'];
      createdAt = DateTime.parse(res['created_at']);
      _controller.forward();
    });
  }

  int get _currentIndex {
    if (status == 'cancelled') return -1;
    return _steps.indexOf(status);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCancelled = status == 'cancelled';

    return Scaffold(
      appBar: AppBar(title: const Text("Track Item")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StatusBadge(status: status),
            const SizedBox(height: 24),

            if (!isCancelled) ...[
              const Text(
                "Order Timeline",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              ...List.generate(_steps.length, (index) {
                final isCompleted = index <= _currentIndex;
                final animation = CurvedAnimation(
                  parent: _controller,
                  curve: Interval(
                    index * 0.15,
                    1,
                    curve: Curves.easeOut,
                  ),
                );

                return AnimatedBuilder(
                  animation: animation,
                  builder: (_, child) {
                    return Opacity(
                      opacity: animation.value,
                      child: Transform.translate(
                        offset: Offset(0, 20 * (1 - animation.value)),
                        child: child,
                      ),
                    );
                  },
                  child: _TimelineTile(
                    title: _label(_steps[index]),
                    timestamp: createdAt,
                    isCompleted: isCompleted,
                    showLine: index != _steps.length - 1,
                  ),
                );
              }),
            ],

            if (isCancelled)
              Padding(
                padding: const EdgeInsets.only(top: 32),
                child: Center(
                  child: Text(
                    "THIS ITEM HAS BEEN CANCELLED",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _label(String status) {
    switch (status) {
      case 'confirmed':
        return 'Order Confirmed';
      case 'ofd':
        return 'Out for Delivery';
      case 'delivered':
        return 'Delivered';
      default:
        return 'Order Placed';
    }
  }
}

// ---------- UNCHANGED WIDGETS ----------

class _TimelineTile extends StatelessWidget {
  final String title;
  final DateTime timestamp;
  final bool isCompleted;
  final bool showLine;

  const _TimelineTile({
    required this.title,
    required this.timestamp,
    required this.isCompleted,
    required this.showLine,
  });

  @override
  Widget build(BuildContext context) {
    final formattedTime =
        DateFormat('d MMM yyyy, hh:mm a').format(timestamp);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isCompleted ? Colors.green : Colors.grey.shade300,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check,
                size: 16,
                color: isCompleted ? Colors.white : Colors.transparent,
              ),
            ),
            if (showLine)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 2,
                height: 48,
                color:
                    isCompleted ? Colors.green : Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: isCompleted
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 4),
                if (isCompleted)
                  Text(
                    formattedTime,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;

    switch (status) {
      case 'delivered':
        color = Colors.green;
        text = 'Delivered';
        break;
      case 'ofd':
        color = Colors.blue;
        text = 'Out for Delivery';
        break;
      case 'confirmed':
        color = Colors.orange;
        text = 'Confirmed';
        break;
      case 'cancelled':
        color = Colors.red;
        text = 'Cancelled';
        break;
      default:
        color = Colors.grey;
        text = 'Placed';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
