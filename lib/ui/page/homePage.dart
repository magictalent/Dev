import 'package:flutter/material.dart';
import 'package:therapistapp/helper/utility.dart';
import 'package:therapistapp/state/appState.dart' as myAppState;
import 'package:provider/provider.dart';

import 'package:therapistapp/ui/page/contact.dart';
import 'package:therapistapp/ui/page/improvement.dart';
import 'package:therapistapp/ui/page/news.dart';
import 'package:therapistapp/ui/page/dashboard/dashboard.dart';
import 'package:therapistapp/widgets/termsDialog.dart';

import 'common/sidebar.dart';

class HomePage extends StatefulWidget {
  final bool showTermsDialog;

  const HomePage({Key? key, this.showTermsDialog = false}) : super(key: key);
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();
  int pageIndex = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      var state = Provider.of<myAppState.AppState>(context, listen: false);
      state.setPageIndex = 0;

      // Only show TermsDialog if explicitly requested (e.g., after login)
      if (widget.showTermsDialog) {
        await showDialog(
          context: context,
          builder: (BuildContext context) {
            return TermsDialog();
          },
        );
      }

      // Don't show interstitial ad automatically anymore
      // Only show it in specific scenarios if needed

      // Note: DashboardScrollHelper.shouldScrollToMembership will be handled
      // by the Dashboard widget itself in its didChangeDependencies
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  void redirectFromDeepLink(Uri deepLink) {
    cprint("Found Url from share: ${deepLink.path}");
  }

  Widget _body() {
    return SafeArea(
      child: Container(
        child: _getPage(Provider.of<myAppState.AppState>(context).pageIndex),
      ),
    );
  }

  Widget _getPage(int index) {
    switch (index) {
      case 0:
        return Dashboard(
          scaffoldKey: _scaffoldKey,
          refreshIndicatorKey: refreshIndicatorKey,
        );
      case 1:
        return Improvement(scaffoldKey: _scaffoldKey);
      case 2:
        return News(scaffoldKey: _scaffoldKey);
      case 3:
        return Contact(scaffoldKey: _scaffoldKey);
      default:
        return Dashboard(scaffoldKey: _scaffoldKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      // bottomNavigationBar: const BottomMenubar(),
      drawer: const SidebarMenu(),
      body: _body(),
    );
  }
}
