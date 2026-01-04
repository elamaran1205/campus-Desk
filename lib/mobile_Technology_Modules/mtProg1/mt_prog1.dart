import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/code_Block_widget.dart';
import 'package:academic_project/Utils/widgets/output_Button_widget.dart';
import 'package:academic_project/Utils/widgets/programInfo_widget.dart';
import 'package:academic_project/mobile_Technology_Modules/mtProg1/mtprog1_output.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MtProg1 extends StatelessWidget {
  final String programTitle;
  final Gradient gradient;

  const MtProg1({
    super.key,
    required this.programTitle,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: gradient)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
          color: MyColors.background,
        ),
        title: Text(
          "Program 1",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: MyColors.background,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InfoSection(
            title: "AIM",
            content:
                "To create an App for Android to display “Hello World” using Android Studio.",
          ),
          // InkWell(
          //   onTap: () {
          //     Get.to(() => Mtprog1Detailedprocedure(gradient: gradient));
          //   },
          //   child: Text(
          //     "More Deatailed Procedure >>>",
          //     style: TextStyle(
          //       fontWeight: FontWeight.bold,
          //       color: MyColors.primaryLight,
          //     ),
          //   ),
          // ),
          SizedBox(height: 10),
          InfoSection(
            title: "PROCEDURE",
            content:
                "Step1: Open Android Studio and start a new Android Studio Project.\nStep 2: Add a new project\nStep3: Add the activity \nStep 4: Add activity name \nStep 5: Coding \nStep 6: Go to Menu bar “Make Project” or press ctrl+f9 to debug the errors \nStep 7: Then click the “Run” button or press shift+f10 to run the project. Choose the “Virtual machine” option and click ok.",
          ),

          CodeSection(
            code: ''' 
package com.example.helloworld;

import android.support.v7.app.AppCompatActivity;
import android.os.Bundle;

public class MainActivity extends AppCompatActivity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);
    }
}
           ''',
            title: 'MainActivity.java ( CODE )',
          ),
          CodeSection(
            title: 'manifest.xml ( CODE )',
            code: '''
<?xml version="1.0" encoding="utf-8"?>

4

<manifest
xmlns:android="http://schemas.android.com/apk/res/android"
package="com.example.tutorialspoint7.myapplication">
<application
android:allowBackup="true"
android:icon="@mipmap/ic_launcher"
android:label="@string/app_name"
android:supportsRtl="true"
android:theme="@style/AppTheme">
<activity android:name=".MainActivity">
<intent-filter>
<action android:name="android.intent.action.MAIN" />
<category

android:name="android.intent.category.LAUNCHER" />

</intent-filter>
</activity>
</application>
</manifest>
 ''',
          ),
          CodeSection(
            title: 'activity_main.xml (Layout File)',
            code: '''
<RelativeLayout
xmlns:android="http://schemas.android.com/apk/res/android"
xmlns:tools="http://schemas.android.com/tools"
android:layout_width="match_parent"
android:layout_height="match_parent" >
<TextView
android:layout_width="wrap_content"
android:layout_height="wrap_content"
android:layout_centerHorizontal="true"
android:layout_centerVertical="true"
android:padding="@dimen/padding_medium"
android:text="@string/hello_world"
tools:context=".MainActivity" />
</RelativeLayout>
''',
          ),
          OutputButtonWidget(
            gradient: gradient,
            onRunTap: () {
              Get.to(() => Mtprog1Output());
            },
          ),
        ],
      ),
    );
  }
}
