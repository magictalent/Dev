import 'package:flutter/material.dart';
import 'package:therapistapp/l10n/app_localizations.dart';
import 'package:therapistapp/model/blogModel.dart';
import 'package:therapistapp/helper/constant.dart';
import 'package:therapistapp/widgets/customAppBar.dart';
import 'package:therapistapp/widgets/customWidgets.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// Blog Detail Page for showing full blog content
class BlogDetailPage extends StatelessWidget {
  final BlogPost blog;

  const BlogDetailPage({Key? key, required this.blog}) : super(key: key);

  // Helper method to construct full image URL
  String _getFullImageUrl(String imagePath) {
    if (imagePath.isEmpty) return '';

    // If it's already a full URL, return as is
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }

    // If it's a relative path, construct full URL
    if (imagePath.startsWith('/uploads/') || imagePath.startsWith('uploads/')) {
      String cleanPath =
          imagePath.startsWith('/') ? imagePath.substring(1) : imagePath;
      return '${Constants.serverUrl}/$cleanPath';
    }

    // If it's just a filename, assume it's in uploads/images/
    return '${Constants.serverUrl}/uploads/images/$imagePath';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        isBackButton: true,
        title: customTitleText(
          blog.title,
        ),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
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
                // Title
                Text(
                  blog.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 10),

                // Author and Date
                Row(
                  children: [
                    Text(
                      'By ${blog.author}',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const Spacer(),
                    Text(
                      '${blog.date.day}/${blog.date.month}/${blog.date.year}',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),

                const SizedBox(height: 15),
                const Divider(color: Colors.grey),
                const SizedBox(height: 15),

                // Main Image
                if (blog.mainImage.isNotEmpty)
                  Container(
                    height: 300,
                    width: double.infinity,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        _getFullImageUrl(blog.mainImage),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child:
                                const Icon(Icons.image_not_supported, size: 50),
                          );
                        },
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                // Overlay Text (if available)
                if (blog.overlayText.isNotEmpty) ...[
                  Text(
                    blog.overlayText,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 15),
                ],

                // News/Description Text
                Text(
                  blog.newsText,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 25),

                // Detailed Images in Row (Two Columns)
                if (blog.detailedImage1.isNotEmpty ||
                    blog.detailedImage2.isNotEmpty) ...[
                  Row(
                    children: [
                      // First detailed image
                      if (blog.detailedImage1.isNotEmpty)
                        Expanded(
                          child: Container(
                            height: 200,
                            margin: const EdgeInsets.only(right: 8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                _getFullImageUrl(blog.detailedImage1),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey[300],
                                    child:
                                        const Icon(Icons.image_not_supported),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),

                      // Second detailed image
                      if (blog.detailedImage2.isNotEmpty)
                        Expanded(
                          child: Container(
                            height: 200,
                            margin: const EdgeInsets.only(left: 8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                _getFullImageUrl(blog.detailedImage2),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey[300],
                                    child:
                                        const Icon(Icons.image_not_supported),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 25),
                ],

                const Divider(color: Colors.grey),
                const SizedBox(height: 20),

                // Detail Text (Footer)
                if (blog.detailText.isNotEmpty) ...[
                  Text(
                    blog.detailText,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                      height: 1.6,
                    ),
                  ),
                ],

                // Views counter
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(Icons.visibility, size: 18, color: Colors.grey[600]),
                    const SizedBox(width: 6),
                    Text(
                      '${blog.views} views',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CommonCardSection extends StatefulWidget {
  final GlobalKey readMoreKey;

  CommonCardSection({required this.readMoreKey});

  @override
  _CommonCardSectionState createState() => _CommonCardSectionState();
}

class _CommonCardSectionState extends State<CommonCardSection> {
  List<BlogPost> blogs = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchBlogs();
  }

  // Helper method to construct full image URL (unused currently but kept for future use)
  // ignore: unused_element
  String _getFullImageUrl(String imagePath) {
    if (imagePath.isEmpty) return '';

    // If it's already a full URL, return as is
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }

    // If it's a relative path, construct full URL
    if (imagePath.startsWith('/uploads/') || imagePath.startsWith('uploads/')) {
      String cleanPath =
          imagePath.startsWith('/') ? imagePath.substring(1) : imagePath;
      return '${Constants.serverUrl}/$cleanPath';
    }

    // If it's just a filename, assume it's in uploads/images/
    return '${Constants.serverUrl}/uploads/images/$imagePath';
  }

  Future<void> _fetchBlogs() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final SharedPreferences sp = await SharedPreferences.getInstance();
      final String? token = sp.getString('token');

      final url = Uri.parse('${Constants.serverUrl}/blog/get_recent_blogs');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json; charset=utf-8',
          'Accept': 'application/json; charset=utf-8',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        // Ensure proper UTF-8 decoding
        final String responseBody = utf8.decode(response.bodyBytes);
        final List<dynamic> blogsData = jsonDecode(responseBody);
        setState(() {
          blogs = blogsData.map((blog) => BlogPost.fromJson(blog)).toList();
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load blogs';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: widget.readMoreKey,
      child: Column(
        children: [
          SizedBox(
            height: 20,
          ),
          if (isLoading)
            Container(
              padding: const EdgeInsets.all(20),
              child: const CircularProgressIndicator(),
            )
          else if (errorMessage != null)
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _fetchBlogs,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          else if (blogs.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              child: const Text('No blogs available'),
            )
          else
            ...blogs.map((blog) => _blogCard(context, blog)).toList(),
        ],
      ),
    );
  }

  Widget _blogCard(BuildContext context, BlogPost blog) {
    // Calculate 6 lines worth of text height (approximate)
    const double lineHeight = 18.0;
    const int maxLines = 6;
    const double fixedDescriptionHeight = lineHeight * maxLines;

    // Fixed icons for the 3 blogs (cycling through them)
    List<IconData> icons = [
      Icons.psychology,
      Icons.mood_bad,
      Icons.heart_broken
    ];
    int blogIndex = blogs.indexOf(blog) % icons.length;

    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.blue,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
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
              // Title
              Text(
                blog.title,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 12),

              // Fixed height description container (6 lines)
              Container(
                height: fixedDescriptionHeight,
                child: Text(
                  blog.newsText.isNotEmpty ? blog.newsText : blog.overlayText,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    height: 1.3,
                  ),
                  maxLines: maxLines,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              const SizedBox(height: 12),

              // Read More Button
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () {
                    _navigateToBlogDetail(context, blog);
                  },
                  child: Text(
                    AppLocalizations.of(context).read_more,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      decoration: TextDecoration.underline,
                      decorationStyle: TextDecorationStyle.dotted,
                      decorationThickness: 2,
                      decorationColor: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: 10,
          right: 15,
          child: Icon(
            icons[blogIndex],
            color: const Color.fromARGB(255, 144, 208, 238),
            size: 60,
          ),
        ),
      ],
    );
  }

  void _navigateToBlogDetail(BuildContext context, BlogPost blog) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BlogDetailPage(blog: blog),
      ),
    );
  }
}
