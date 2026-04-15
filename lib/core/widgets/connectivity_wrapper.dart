import 'dart:async';
import 'package:boilerplate/core/services/connectivity_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Wraps the entire app and shows an animated banner when the device goes
/// offline, and a brief "back online" confirmation when connectivity returns.
class ConnectivityWrapper extends StatefulWidget {
  final Widget child;
  const ConnectivityWrapper({super.key, required this.child});

  @override
  State<ConnectivityWrapper> createState() => _ConnectivityWrapperState();
}

class _ConnectivityWrapperState extends State<ConnectivityWrapper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<Offset> _slide;

  StreamSubscription<bool>? _sub;
  bool _isOffline = false;
  bool _showingOnline = false;
  Timer? _onlineTimer;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

    _init();
  }

  Future<void> _init() async {
    final connected = await ConnectivityService.instance.isConnected;
    if (!mounted) return;
    if (!connected) _goOffline();

    _sub = ConnectivityService.instance.onStatusChanged.listen((online) {
      if (!mounted) return;
      if (online) {
        _goOnline();
      } else {
        _goOffline();
      }
    });
  }

  void _goOffline() {
    _onlineTimer?.cancel();
    setState(() {
      _isOffline = true;
      _showingOnline = false;
    });
    _ctrl.forward();
  }

  void _goOnline() {
    setState(() {
      _isOffline = false;
      _showingOnline = true;
    });
    // Banner stays visible (slide stays out) to show "back online"
    _onlineTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _showingOnline = false);
      _ctrl.reverse();
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _onlineTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bannerColor = _isOffline ? const Color(0xFFef4444) : const Color(0xFF22c55e);
    final icon = _isOffline ? Icons.wifi_off_rounded : Icons.wifi_rounded;
    final message = _isOffline ? 'Internet aloqasi yo\'q' : 'Internet ulandi';

    return Stack(
      children: [
        widget.child,
        if (_isOffline || _showingOnline)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SlideTransition(
              position: _slide,
              child: Material(
                color: Colors.transparent,
                child: SafeArea(
                  bottom: false,
                  child: Container(
                    width: double.infinity,
                    color: bannerColor,
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, color: Colors.white, size: 16.sp),
                        SizedBox(width: 8.w),
                        Text(
                          message,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
