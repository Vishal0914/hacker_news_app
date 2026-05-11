import 'package:flutter/material.dart';
import 'package:hacker_news_app/models/story_model.dart';
import 'package:hacker_news_app/services/api_services.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';

class DetailsScreen extends StatefulWidget {
  final int storyId;

  DetailsScreen({required this.storyId});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  StoryModel? story;
  List<StoryModel> comments = [];
  bool isLoadingComments = true;

  void initState() {
    super.initState();
    fetchStory();
  }

  Future<void> fetchStory() async {
    final fetchedStory = await ApiServices().getStoryDetails(widget.storyId);
    setState(() {
      story = fetchedStory;
    });

    if (fetchedStory.kids != null && fetchedStory.kids!.isNotEmpty) {
      final fetchedComments = await ApiServices().getComments(
        fetchedStory.kids!.cast(),
      );
      setState(() {
        comments = fetchedComments;
        isLoadingComments = false;
      });
    } else {
      setState(() {
        isLoadingComments = false;
      });
    }
  }

  Future<void> openUrl(String? urlString) async {
    if (urlString == null || urlString.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("No URL available for this story")),
      );
      return;
    }

    final Uri uri = Uri.parse(urlString);
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw Exception('Could not launch $uri');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Could not open browser: $e")));
    }
  }

  String formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    return timeago.format(date);
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actionsPadding: EdgeInsets.symmetric(horizontal: 15),
        title: Text(
          "Story Details",
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
        ),
        actions: [
          Icon(Icons.bookmark_border),
          SizedBox(width: 8),
          Icon(Icons.more_vert),
        ],
      ),
      body: story == null
          ? Center(
        child: CircularProgressIndicator(color: Colors.deepOrangeAccent),
      )
          : SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Text(
                    story!.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                    ),
                  ),
                  SizedBox(height: 15),
                  Row(
                    children: [
                      Text("by ${story!.by}"),
                      SizedBox(width: 10),
                      Text(formatTime(story!.time ?? 0)),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.arrow_upward_rounded,
                        color: Colors.deepOrangeAccent,
                      ),
                      Text("${story!.score.toString()} points"),
                      SizedBox(width: 20),
                      Icon(Icons.mode_comment_outlined),
                      Text(" ${story!.descendants} comments"),
                      SizedBox(width: 20),
                      Icon(Icons.share),
                      Text(" Share"),
                    ],
                  ),
                  SizedBox(height: 10),
                  Divider(thickness: 2),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.blur_circular_rounded, size: 25),
                      TextButton(
                        onPressed: () {
                          openUrl(story!.url!);
                        },
                        child: Text(
                          "Open in Browser",
                          style: TextStyle(
                            color: Colors.deepOrangeAccent,
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 15),
              Text("COMMENTS"),
              Divider(thickness: 2),
              SizedBox(height: 10),
              isLoadingComments
                  ? Center(
                child: CircularProgressIndicator(
                  color: Colors.deepOrangeAccent,
                ),
              )
                  : comments.isEmpty
                  ? Text("No comments available")
                  : ListView.builder(
                  itemCount: comments.length,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final comment = comments[index];
                    return Card(
                      child: ListTile(
                        title: Text(comment.by,style: TextStyle(fontSize: 16,fontWeight: FontWeight.w600),),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(formatTime(story!.time ?? 0)),
                            SizedBox(height: 10,),
                            Text(comments[index].text??""),
                            SizedBox(height: 15,),
                            Row(
                              children: [
                                Icon(
                                  Icons.arrow_upward_rounded,
                                  color: Colors.deepOrangeAccent,
                                ),
                                SizedBox(width: 5,),
                                Icon(Icons.arrow_downward_rounded,),
                                SizedBox(width: 7,),
                                Text("Reply"),
                              ],
                            )
                          ],
                        )
                      ),
                    );
                  }),
            ],
          ),
        ),
      ),
    );
  }
}
