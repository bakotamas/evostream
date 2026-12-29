import 'package:evostream/data/app_data.dart';
import 'package:evostream/data/data_host.dart';
import 'package:flutter/widgets.dart';

/// Gives the app the data of [host], and starts it over when that is replaced
/// by another, so that no page is left with the old one.
class DataHostScope extends StatefulWidget {
  const DataHostScope({required this.host, required this.child, super.key});

  final DataHost host;
  final Widget child;

  @override
  State<DataHostScope> createState() => _DataHostScopeState();
}

class _DataHostScopeState extends State<DataHostScope> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => widget.host.data.sync?.sync(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.host,
      builder: (context, _) => AppDataScope(
        key: ObjectKey(widget.host.data),
        data: widget.host.data,
        host: widget.host,
        child: widget.child,
      ),
    );
  }
}
