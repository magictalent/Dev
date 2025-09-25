import 'package:flutter/material.dart';
import 'package:therapistapp/state/authState.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:therapistapp/widgets/customWidgets.dart';
import 'package:provider/provider.dart';
import 'package:therapistapp/widgets/topAppBar.dart';

import 'package:therapistapp/l10n/app_localizations.dart';

class News extends StatelessWidget {
  const News({Key? key, required this.scaffoldKey, this.refreshIndicatorKey})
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
          child: _NewsPageBody(
            refreshIndicatorKey: refreshIndicatorKey,
            scaffoldKey: scaffoldKey,
          ),
        ),
      ),
    );
  }
}

class _NewsPageBody extends StatefulWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final GlobalKey<RefreshIndicatorState>? refreshIndicatorKey;
  _NewsPageBody(
      {Key? key, required this.scaffoldKey, this.refreshIndicatorKey})
      : super(key: key);

  @override
  __NewsPageBodyState createState() => __NewsPageBodyState();
}

class __NewsPageBodyState extends State<_NewsPageBody> {
  // bool english = true;

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthState>(
      builder: (context, state, child) {
        return CustomScrollView(
          slivers: <Widget>[
            // _buildSliverAppBar(context),
            SliverToBoxAdapter(
              child: Container(
                height: context.height - 135,
                color: Colors.white,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildNewsSection(
                        context,
                        title: AppLocalizations.of(context).news1_title,
                        imagePath: 'assets/images/slider4.webp',
                        description: AppLocalizations.of(context).news1_desc,
                        detailImages: [
                          'assets/images/slider4.webp',
                          'assets/images/slider4.webp',
                        ],
                        footerText: AppLocalizations.of(context).news1_footer,
                      ),
                      _buildNewsSection(
                        context,
                        title: AppLocalizations.of(context).news2_title,
                        imagePath: 'assets/images/slider4.webp',
                        description: AppLocalizations.of(context).news2_desc,
                        detailImages: [
                          'assets/images/slider4.webp',
                          'assets/images/slider4.webp',
                        ],
                        footerText: AppLocalizations.of(context).news2_footer,
                      ),
                      _buildNewsSection(
                        context,
                        title: AppLocalizations.of(context).news3_title,
                        imagePath: 'assets/images/slider4.webp',
                        description: AppLocalizations.of(context).news3_desc,
                        detailImages: [
                          'assets/images/slider4.webp',
                          'assets/images/slider4.webp',
                        ],
                        footerText: AppLocalizations.of(context).news3_footer,
                      ),
                    ],
                  ),
                ),
              ) 
            ),
          ],
        );
      },
    );
  }

  Widget _buildNewsSection(
    BuildContext context, {
    required String title,
    required String imagePath,
    required String description,
    required String footerText,
    required List<String> detailImages,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      padding: EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            textAlign: TextAlign.left,
          ),
          SizedBox(height: 5),
          Divider(color: Colors.grey),
          SizedBox(height: 5),
          Container(
            height: 200,
            child: Center(
              child: Image.asset(
              imagePath,
              fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(height: 5),
          Divider(color: Colors.grey),
          SizedBox(height: 5),
          Text(
            description,
            style: TextStyle(fontSize: 12),
            textAlign: TextAlign.left,
          ),
          SizedBox(height: 5),
          Divider(color: Colors.grey),
          SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: detailImages
                .map((image) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Image.asset(
                          image,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ))
                .toList(),
          ),
          SizedBox(height: 5),
          Divider(color: Colors.grey),
          SizedBox(height: 5),
          Text(
            footerText,
            style: TextStyle(fontSize: 12),
            textAlign: TextAlign.left,
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}
