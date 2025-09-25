import 'package:flutter/material.dart';

class LinkPreviewer extends StatelessWidget {
  const LinkPreviewer({Key? key, this.url, this.text}) : super(key: key);
  final String? url;
  final String? text;

  String? getUrl() {
    if (text == null) {
      return null;
    }

    RegExp reg = RegExp(
        r"(https?|http)://[-A-Za-z0-9+&@#/%?=~_|!:,.;]+[-A-Za-z0-9+&@#/%=~_|]*");
    Iterable<Match> _matches = reg.allMatches(text!);
    if (_matches.isNotEmpty) {
      return _matches.first.group(0);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    var uri = url ?? getUrl();
    if (uri == null) {
      return const SizedBox.shrink();
    }
    return const SizedBox.shrink();
  }
}