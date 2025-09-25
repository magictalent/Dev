import 'package:flutter/material.dart';
import 'package:therapistapp/state/authState.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:therapistapp/widgets/customWidgets.dart';
import 'package:provider/provider.dart';
import 'package:therapistapp/widgets/topAppBar.dart';

import 'package:therapistapp/l10n/app_localizations.dart';

class Contact extends StatelessWidget {
  const Contact(
      {Key? key, required this.scaffoldKey, this.refreshIndicatorKey})  
      : super(key: key);

  final GlobalKey<RefreshIndicatorState>? refreshIndicatorKey;
  final GlobalKey<ScaffoldState> scaffoldKey;

  Widget _floatingActionButton(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        Navigator.of(context).pushNamed('/ChatScreenPage');
      },
      child: customIcon(
        context,
        icon: Icons.chat,
        isTwitterIcon: true,
        iconColor: Theme.of(context).colorScheme.onPrimary,
        size: 25,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TopAppBar(
        scaffoldKey: scaffoldKey,
      ),
      floatingActionButton: _floatingActionButton(context),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SizedBox(
          height: context.height,
          width: context.width,
          child: _ContactPageBody(
            refreshIndicatorKey: refreshIndicatorKey,
            scaffoldKey: scaffoldKey,
          ),
        ),
      ),
    );
  }
}

class _ContactPageBody extends StatefulWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final GlobalKey<RefreshIndicatorState>? refreshIndicatorKey;

  _ContactPageBody(
      {Key? key, required this.scaffoldKey, this.refreshIndicatorKey})
      : super(key: key);

  @override
  __ContactPageBodyState createState() => __ContactPageBodyState();
}

class __ContactPageBodyState extends State<_ContactPageBody> {

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthState>(
      builder: (context, state, child) {
        return CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Container(
                height: context.height - 135,
                color: Colors.white,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        padding: EdgeInsets.all(12), 
                        child: Center(
                          child: Text(
                            AppLocalizations.of(context).contact_us,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16.0),
                      Center(
                        child: Container(
                        padding: EdgeInsets.all(12),
                        height: 300,
                        child: Image.asset(
                          'assets/images/contact.webp',
                          fit: BoxFit.cover,
                        ),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                        padding: EdgeInsets.all(6), 
                        child: TextField(
                          decoration: InputDecoration(
                            labelText: AppLocalizations.of(context).name,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                        padding: EdgeInsets.all(6), 
                        child: TextField(
                          decoration: InputDecoration(
                            labelText: AppLocalizations.of(context).email,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                        padding: EdgeInsets.all(6), 
                        child: TextField(
                          maxLines: 5,
                          decoration: InputDecoration(
                            labelText: AppLocalizations.of(context).message,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                        padding: EdgeInsets.all(6), 
                        child: Center(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              side: BorderSide(color: Colors.white, width: 2.0),
                              elevation: 0, // Set elevation to 0
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              backgroundColor: Colors.blue,
                              minimumSize:
                                  Size(double.infinity, 50), // Increase width
                            ),
                            onPressed: () {
                              // Handle sign in
                              // Navigator.of(context).pushReplacementNamed('/home');
                            },
                            child: Text(
                              AppLocalizations.of(context).send_message,
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
