import 'package:flutter/material.dart';
import 'package:hacker_news_app/services/api_services.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../models/story_model.dart';
import 'details_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ApiServices apiService = ApiServices();
  List<StoryModel> stories = [];

  void initState() {
    super.initState();
    fetchStories();
  }

  Future<void> fetchStories() async {
    final ids = await apiService.getStoryId();
    for (var id in ids) {
      final story = await apiService.getStoryDetails(id);
      setState(() {
        stories.add(story);
      });
    }
  }

  String formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    return timeago.format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actionsPadding: EdgeInsets.symmetric(horizontal: 15),
        title: Text(
          "Hacker News",
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 22),
        ),
        backgroundColor: Colors.deepOrangeAccent,
        foregroundColor: Colors.white,
        leading: Icon(Icons.menu),
        actions: [Icon(Icons.search)],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10),
              Text(
                "TOP STORIES",
                style: TextStyle(
                  fontSize: 17,
                  color: Colors.deepOrangeAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 10),
              stories.isEmpty
                  ? Center(
                      child: CircularProgressIndicator(
                        color: Colors.deepOrangeAccent,
                      ),
                    )
                  : ListView.builder(
                      physics: NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: stories.length,
                      itemBuilder: (context, index) {
                        final story = stories[index];
                        return Card(
                          child: ListTile(
                            leading: Text(
                              "${index + 1}",
                              style: TextStyle(
                                color: Colors.deepOrangeAccent,
                                fontSize: 20,
                              ),
                            ),
                            title: Text(story.title,style: TextStyle(fontWeight: FontWeight.w500),),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 12,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text("by ${story.by}"),
                                    Text(formatTime(story.time ?? 0)),
                                  ],
                                ),
                                Wrap(
                                  spacing: 12,
                                  children: [
                                    Text("${story.score.toString()} points"),
                                    Text(
                                      "${story.descendants.toString()} comments",
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: IconButton(onPressed: (){
                              Navigator.push(context, MaterialPageRoute(builder: (context)=>DetailsScreen(storyId: story.id,)));
                            }, icon: Icon(Icons.chevron_right)),
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
