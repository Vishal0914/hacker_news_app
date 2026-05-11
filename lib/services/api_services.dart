import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/story_model.dart';

class ApiServices {
  Future<List<dynamic>> getStoryId() async {
    final response = await http.get(
      Uri.parse("https://hacker-news.firebaseio.com/v0/topstories.json"),
    );
    return jsonDecode(response.body);
  }

  Future<StoryModel>getStoryDetails(int id) async {
    final response = await http.get(
      Uri.parse("https://hacker-news.firebaseio.com/v0/item/$id.json"),
    );
    final data= jsonDecode(response.body);

    return StoryModel.fromJson(data);
  }


  Future<List<StoryModel>>getComments(List<int>commentsIds)async{
    List<StoryModel>comments=[];
    for(var id in commentsIds){
      final comment =await getStoryDetails(id);
      comments.add(comment);
    }
    return comments;
  }
}
