import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:train_schedule/api/repoApi.dart';
import 'package:train_schedule/model/repo.dart';




class RepoController extends GetxController  {

  late String owner ;
  late String repoId ;
  RepoController({required this.owner, required this.repoId});

  RxList<Repo> repo = <Repo>[].obs; // Initialize as RxList with .obs

  static var isLoading = false.obs;

  RepoApi _repoApi = RepoApi();

  @override
  void onInit() {
    super.onInit();
    getRepoApi();
  }

  Future<void> getRepoApi() async {
    print(owner);
    try {
      isLoading(true);
      repo.assignAll(await _repoApi.getRepoApi(owner , repoId));
    } catch (error) {
      print('Error: $error');
    } finally {
      isLoading(false);
    }
  }
}
