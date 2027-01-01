import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class BandeauConnexion extends StatelessWidget {
  final Widget child;
  const BandeauConnexion({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ConnectivityResult>>(
      stream: Connectivity().onConnectivityChanged,
      builder: (context, snap) {
        final horsLigne =
            snap.data?.contains(ConnectivityResult.none) ?? false;
        return Column(
          children: [
            Expanded(child: child),
            if (horsLigne)
              const Material(
                color: Colors.red,
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    width: double.infinity,
                    child: Text('Pas de connexion Internet',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}