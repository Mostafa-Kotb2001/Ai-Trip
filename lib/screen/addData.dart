import 'package:flutter/material.dart';
import 'package:train_schedule/screen/repoData.dart';

class AddData extends StatefulWidget{
 @override
 _AddDataState createState () => new _AddDataState();
}

class _AddDataState extends State<AddData>{

  TextEditingController owner = TextEditingController();
  TextEditingController repoId = TextEditingController();

  void dataEntry(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: owner,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  hintText: 'Enter OwnerId',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: repoId,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  hintText: 'Enter RepoId',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RepoData(
                        owner: owner.text,
                        repoId: repoId.text,
                      ),
                    ),
                  );
                },
                child: Text('OK'),
              ),
            ],
          ),
        );
      },
    );
  }



  @override
  Widget build(BuildContext context){
    return  Scaffold(
      appBar:  AppBar(
        title:  const Text("Data Management"),
      ),
      body:  Center(
        child: ElevatedButton(
          onPressed: () {
            dataEntry(context);
          },
          child: Text("Add Data"),
        )
      )

    );
  }
}