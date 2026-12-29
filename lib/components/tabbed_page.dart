import 'package:evostream/models/server/sync_indicator.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/splice_ui.dart';

/// A page with [tabs], by their labels.
class TabbedPage extends StatelessWidget {
  const TabbedPage({
    required this.title,
    required this.tabs,
    super.key,
  });

  final String title;
  final Map<String, Widget> tabs;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: AppPage.fixed(
        title: title,
        scrolledUnder: false,
        actions: const [SyncIndicator()],
        body: Column(
          children: [
            TabStrip(
              expand: true,
              tabs: [for (final label in tabs.keys) TabItem(label)],
            ),
            Expanded(child: TabBarView(children: [...tabs.values])),
          ],
        ),
      ),
    );
  }
}
