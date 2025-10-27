import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:train_schedule/model/repo.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controller/repoController.dart';

class RepoData extends StatelessWidget {
  final String owner;
  final String repoId;

  RepoData({required this.owner, required this.repoId});

  Future<void> _launchURL(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  Future<void> _downloadFile(String url) async {
    try {
      final response = await http.get(Uri.parse(url));

      final Directory appDocDir = await getApplicationDocumentsDirectory();
      final String filePath = '${appDocDir.path}/temp/$owner/$repoId/downloaded_file'; // Specify your file path and name here

      final File file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      // Optionally, launch the downloaded file
      await _launchURL(filePath);
    } catch (e) {
      print('Error downloading file: $e');
    }
  }

  Future<void> path() async {
    try {
      final Directory appDocDir = await getApplicationDocumentsDirectory();
      final Directory newDir = Directory('${appDocDir.path}/temp/$owner/$repoId');
      final Directory newDir2 = Directory('${appDocDir.path}/data_repo/$owner/$repoId');

      if (await newDir2.exists()) {
        print('Directory already exists');
      } else {
        await newDir2.create(recursive: true);
        print('Directory created: ${newDir2.path}');
      }

      if (await newDir.exists()) {
        print('Directory already exists');
      } else {
        await newDir.create(recursive: true);
        print('Directory created: ${newDir.path}');
      }
    } catch (e) {
      print('Error creating directory: $e');
    }

    try {
      // Get the application documents directory
      final Directory appDocDir = await getApplicationDocumentsDirectory();

      // Define the path for the new JSON file
      final File jsonFile = File('${appDocDir.path}/temp/$owner/$repoId/data.json');

      if (await jsonFile.exists()) {
        print('jsonFile already exists');
      } else {
        await jsonFile.create(recursive: true);
        Map<String, dynamic> jsonContent = {
          'owner': owner,
          'repoId': repoId,
        };

        String jsonString = jsonEncode(jsonContent);

        await jsonFile.writeAsString(jsonString);
        print('Directory created: ${jsonFile.path}');
      }
    } catch (e) {
      print('Error creating JSON file: $e');
    }
  }

  Future<void> _readJson() async {
    try {
      final Directory appDocDir = await getApplicationDocumentsDirectory();

      final File jsonFile = File('${appDocDir.path}/temp/$owner/$repoId/data.json');

      // Check if file exists
      if (await jsonFile.exists()) {
        // Read the JSON file
        String jsonString = await jsonFile.readAsString();
        Map<String, dynamic> jsonData = jsonDecode(jsonString);

        print('Existing JSON data: $jsonData');
      } else {
        print('File noe exist');
      }
    } catch (e) {
      print('Error reading or writing JSON file: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final RepoController repoController = Get.put(RepoController(owner: owner, repoId: repoId));

    return Scaffold(
      appBar: AppBar(
        title: const Text("Data Management"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Obx(() {
          if (RepoController.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else if (repoController.repo.isNotEmpty) {
            path();
            _readJson();
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: repoController.repo.length,
              itemBuilder: (context, index) {
                final repo = repoController.repo[index];
                if (repo != null && repo is Repo) {
                  return Card(
                    child: Container(
                      width: 300,
                      height: 90,
                      margin: const EdgeInsets.symmetric(horizontal: 5.0),
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: GestureDetector(
                              onTap:() => _downloadFile
                                (repo.assets[0].browserDownloadUrl.toString()),
                              child: Text(
                                repo.assets[0].browserDownloadUrl.toString(),
                                style: const TextStyle(
                                  color: Colors.blue,
                                  decoration: TextDecoration.underline,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          ),
                          const SizedBox(width: 20,),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(repo.tagName),
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  return const Text('Error: Invalid repository data');
                }
              },
            );
          } else {
            return const Text('Error: No repository data available');
          }
        }),
      ),
    );
  }
}

