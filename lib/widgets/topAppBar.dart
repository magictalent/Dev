import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:therapistapp/state/languageState.dart';

class TopAppBar extends StatelessWidget implements PreferredSizeWidget {
  final GlobalKey<ScaffoldState>? scaffoldKey;

  const TopAppBar({Key? key, this.scaffoldKey}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final languageState = Provider.of<LanguageState>(context, listen: false);

    return AppBar(
      leading: Builder(
        builder: (BuildContext context) {
          return IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              /// ✅ **Ensures the drawer always opens correctly**
              if (scaffoldKey?.currentState != null) {
                scaffoldKey!.currentState!.openDrawer();
              } else {
                /// ✅ If scaffoldKey is null, use context to open drawer
                Scaffold.maybeOf(context)?.openDrawer();
              }
            },
          );
        },
      ),
      title: Image.asset('assets/images/icon-480.webp', height: 40),
      centerTitle: true,
      iconTheme: IconThemeData(color: Theme.of(context).primaryColor),
      backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(0.0),
        child: Container(
          color: Colors.grey.shade200,
          height: 1.0,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => languageState.toggleLanguage(),
          icon: Image.asset(
            languageState.isEnglish
                ? 'assets/images/en.webp'
                : 'assets/images/es.webp',
            width: 24,
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
