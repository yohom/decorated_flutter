import 'package:material_ui/material_ui.dart';

class PreferredTabController extends StatelessWidget {
  const PreferredTabController({
    super.key,
    this.initialIndex = 0,
    this.onTabChanged,
    this.notifier,
    required this.length,
    required this.child,
  });

  final ValueChanged<int>? onTabChanged;
  final ValueNotifier<int>? notifier;
  final int length;
  final int initialIndex;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: length,
      initialIndex: initialIndex,
      child: _ChildWrapper(
        notifier: notifier,
        onTabChanged: onTabChanged,
        child: child,
      ),
    );
  }
}

class _ChildWrapper extends StatefulWidget {
  const _ChildWrapper({
    required this.notifier,
    required this.onTabChanged,
    required this.child,
  });

  final ValueNotifier<int>? notifier;
  final ValueChanged<int>? onTabChanged;
  final Widget child;

  @override
  State<_ChildWrapper> createState() => _ChildWrapperState();
}

class _ChildWrapperState extends State<_ChildWrapper> {
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    widget.notifier?.addListener(_handleNotify);
  }

  @override
  void didUpdateWidget(_ChildWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.notifier == oldWidget.notifier) return;
    oldWidget.notifier?.removeListener(_handleNotify);
    widget.notifier?.addListener(_handleNotify);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = DefaultTabController.of(context);
    if (identical(controller, _tabController)) return;
    _tabController?.removeListener(_handleCallback);
    _tabController = controller..addListener(_handleCallback);
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  @override
  void dispose() {
    _tabController?.removeListener(_handleCallback);
    widget.notifier?.removeListener(_handleNotify);
    super.dispose();
  }

  void _handleNotify() {
    _tabController?.animateTo(widget.notifier!.value);
  }

  void _handleCallback() {
    if (mounted && !_tabController!.indexIsChanging) {
      final index = _tabController!.index;
      widget.notifier?.value = index;
      widget.onTabChanged?.call(index);
    }
  }
}
