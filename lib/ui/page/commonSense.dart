import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:therapistapp/state/authState.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:therapistapp/widgets/customWidgets.dart';
import 'package:therapistapp/widgets/customAppBar.dart';
import 'package:therapistapp/l10n/app_localizations.dart';
import 'package:therapistapp/model/blogModel.dart';
import 'package:therapistapp/helper/constant.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CommonSensePage extends StatelessWidget {
  final String title;

  const CommonSensePage({Key? key, required this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        isBackButton: true,
        title: customTitleText(
          'Latest Blogs',
        ),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SizedBox(
          height: context.height,
          width: context.width,
          child: const _BlogListBody(),
        ),
      ),
    );
  }
}

class _BlogListBody extends StatefulWidget {
  const _BlogListBody({Key? key}) : super(key: key);

  @override
  __BlogListBodyState createState() => __BlogListBodyState();
}

class __BlogListBodyState extends State<_BlogListBody> {
  List<BlogPost> blogs = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchBlogs();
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
    return Consumer<AuthState>(
      builder: (context, state, child) {
        return CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: RefreshIndicator(
                onRefresh: _fetchBlogs,
                child: Container(
                  height: context.height - 135,
                  color: Colors.white,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        if (isLoading)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(50.0),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (errorMessage != null)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                children: [
                                  Text(
                                    errorMessage!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  ElevatedButton(
                                    onPressed: _fetchBlogs,
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else if (blogs.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(50.0),
                              child: Text(
                                'No blogs available',
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          )
                        else
                          ...blogs
                              .map((blog) =>
                                  _buildBlogPreviewCard(context, blog))
                              .toList(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBlogPreviewCard(BuildContext context, BlogPost blog) {
    // Calculate 6 lines worth of text height (approximate)
    const double lineHeight = 20.0;
    const int maxLines = 6;
    const double fixedDescriptionHeight = lineHeight * maxLines;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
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
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 8),

          // Author and Date
          Row(
            children: [
              Text(
                'By ${blog.author}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const Spacer(),
              Text(
                '${blog.date.day}/${blog.date.month}/${blog.date.year}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Main Image (smaller for preview)
          if (blog.mainImage.isNotEmpty)
            Container(
              height: 200,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: blog.mainImage.startsWith('http')
                    ? Image.network(
                        blog.mainImage,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.image_not_supported),
                          );
                        },
                      )
                    : Image.asset(
                        blog.mainImage,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.image_not_supported),
                          );
                        },
                      ),
              ),
            ),

          const SizedBox(height: 12),

          // Fixed height description container (6 lines)
          Container(
            height: fixedDescriptionHeight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    blog.newsText.isNotEmpty ? blog.newsText : blog.overlayText,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                      height: 1.4,
                    ),
                    maxLines: maxLines,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Read More Button and Views
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton(
                onPressed: () {
                  _navigateToBlogDetail(context, blog);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Read More',
                  style: TextStyle(fontSize: 14),
                ),
              ),
              Row(
                children: [
                  Icon(Icons.visibility, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    '${blog.views} views',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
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

// New page for showing full blog content
class BlogDetailPage extends StatelessWidget {
  final BlogPost blog;

  const BlogDetailPage({Key? key, required this.blog}) : super(key: key);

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
                      child: blog.mainImage.startsWith('http')
                          ? Image.network(
                              blog.mainImage,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image_not_supported,
                                      size: 50),
                                );
                              },
                            )
                          : Image.asset(
                              blog.mainImage,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image_not_supported,
                                      size: 50),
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
                              child: blog.detailedImage1.startsWith('http')
                                  ? Image.network(
                                      blog.detailedImage1,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Container(
                                          color: Colors.grey[300],
                                          child: const Icon(
                                              Icons.image_not_supported),
                                        );
                                      },
                                    )
                                  : Image.asset(
                                      blog.detailedImage1,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Container(
                                          color: Colors.grey[300],
                                          child: const Icon(
                                              Icons.image_not_supported),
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
                              child: blog.detailedImage2.startsWith('http')
                                  ? Image.network(
                                      blog.detailedImage2,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Container(
                                          color: Colors.grey[300],
                                          child: const Icon(
                                              Icons.image_not_supported),
                                        );
                                      },
                                    )
                                  : Image.asset(
                                      blog.detailedImage2,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Container(
                                          color: Colors.grey[300],
                                          child: const Icon(
                                              Icons.image_not_supported),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppLocalizations.of(context).how_to_treat,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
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
