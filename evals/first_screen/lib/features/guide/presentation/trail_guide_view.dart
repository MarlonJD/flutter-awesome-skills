import 'package:flutter/widgets.dart';

class TrailGuideView extends StatelessWidget {
  const TrailGuideView({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFF8F7F3),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Trail guide', style: TextStyle(fontSize: 28)),
              SizedBox(height: 12),
              Text('Stay on marked paths and leave gates as you found them.'),
            ],
          ),
        ),
      ),
    );
  }
}
