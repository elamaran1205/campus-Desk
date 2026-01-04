import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/code_Block_widget.dart';
import 'package:academic_project/Utils/widgets/output_Button_widget.dart';
import 'package:academic_project/Utils/widgets/programInfo_widget.dart';
import 'package:academic_project/mobile_Technology_Modules/mtProg3/mtProg3_output.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MtProg3 extends StatelessWidget {
  final Gradient gradient;

  const MtProg3({super.key, required this.gradient});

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
          "Program 3",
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
                "To create an App to open multiple options using Android Studio.",
          ),
          SizedBox(height: 10),
          InfoSection(
            title: "PROCEDURE",
            content: '''
Step1: Open Android Studio and start a new Android Studio Project.
Step 2: Add a new project
Step3: Add the activity, click Next
Step 4: Add activity name, click Finish
Step 5: Code in main_xml file and Activity
Step 6: Go to Menu bar “Make Project” or press ctrl+f9 to debug the errors
Step 7:Create the new activity_second.xml file. (XML File directory :App -> res-> layout). Put your activity name, followed by clicking OK.
''',
          ),
          //first xml code
          CodeSection(
            title: 'activity_first.xml code ',
            code: '''
<?xml version="1.0" encoding="utf-8"?> 
<RelativeLayout 
xmlns:android="http://schemas.android.com/apk/res/android" xmlns:tools="http://schemas.android.com/tools" 
xmlns:app="http://schemas.android.com/apk/res-auto" android:layout_width="match_parent" 
android:layout_height="match_parent" 
tools:context="ganeshannt.frist.FristActivity"> 
<Button 
android:id="@+id/button2"

android:layout_width="wrap_content" android:layout_height="wrap_content" android:onClick="Ganesh" 
android:text="click third activity" android:textColor="@color/colorPrimary" app:layout_constraintTop_toTopOf="parent" tools:layout_editor_absoluteX="168dp" android:layout_alignParentBottom="true" android:layout_toEndOf="@+id/text" android:layout_marginBottom="196dp" /> 
<TextView 
android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="This s my first app!" android:id="@+id/text" 
tools:layout_editor_absoluteY="8dp" tools:layout_editor_absoluteX="8dp" /> <Button 
android:layout_width="wrap_content" android:layout_height="wrap_content" android:id="@+id/button" 
android:text="click second activity" android:textColor="@color/colorPrimary"
 

android:onClick="Ganesh" 
tools:layout_editor_absoluteX="168dp" 
app:layout_constraintTop_toTopOf="parent" 
android:layout_above="@+id/button2" 
android:layout_alignStart="@+id/button2" 
android:layout_marginBottom="40dp" /> 
</RelativeLayout> 

''',
          ),
          InfoSection(
            title: 'Step 8',
            content: '''
Go to activity_second.xml, followed by clicking the text bottom.
This XML file contains the designing code for an Android app. In activity_second.xml, the code given below. 
''',
          ),
          //second xml code
          CodeSection(
            title: 'activity_second.xml code',
            code: '''
<?xml version="1.0" encoding="utf-8"?> 
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/and roid" 
android:orientation="vertical" android:layout_width="match_pare nt" 
android:layout_height="match_parent"> 
<TextView 
android:layout_width="wrap_content" 
android:layout_height="wrap_content" 
android:layout_margin="20pt" 
android:text="second acticity is working...." 
android:textAllCaps="true" 
android:textColor="@color/colorPrimaryDark"/>
13 
</LinearLayout> 

''',
          ),
          // third xml code
          InfoSection(
            title: 'Step 9',
            content: '''
Repeat the step 7and create an activity_third.xml. Go to activity_third.xml, followed by clicking text bottom. This XML file contains designing the code for an Android app. In an activity_third.xml, code below. 
''',
          ),
          CodeSection(
            title: 'activity_third.xml code ',
            code: '''
<?xml version="1.0" encoding="utf-8"?> 
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/and roid" 
android:orientation="vertical" android:layout_width="match_pare nt" 
android:layout_height="match_parent"> 
<TextView 
android:layout_width="wrap_content" 
android:layout_height="wrap_content" 
android:layout_margin="20pt" 
android:text="Third activity is working......... " 
android:textAllCaps="true" 
android:textColor="@color/colorPrimary" 
/> 
</LinearLayout> 

''',
          ),
          // first java code
          InfoSection(
            title: 'Step 10',
            content: '''
In FirstActivity.java, copy and paste the code given below. Java programming is the backend language for Android. Do not replace your package name, else an app will not run. The code given below contains my package name. FirstActivity.java code is given below.
''',
          ),
          CodeSection(
            title: 'FirstActivity.java,',
            code: ''' 
package ganeshannt.frist; 
import android.content.Intent; 
import android.os.Bundle; 
import android.support.v7.app.AppCompatActivity; 
import android.view.View; 
import android.widget.Button; 
import android.widget.TextView; 
public class FristActivity extends AppCompatActivity { TextView textView; 
@Override 
protected void onCreate(Bundle savedInstanceState) { super.onCreate(savedInstanceState); 
setContentView(R.layout.activity_frist); 
textView = (TextView) findViewById(R.id.text); 
} 
public void Ganesh(View View) 
{ 
String button_text; 
button_text =((Button)View).getText().toString(); if(button_text.equals("click second activity")) 
{ Intent ganesh = new Intent(this,SecondActivity.class); startActivity(ganesh);
15 
} 
else if (button_text.equals("click third activity")){ 
Intent mass = new Intent(this,ThirdActivity.class); startActivity(mass); 
} 
} 
}

           ''',
          ),
          // second java code
          InfoSection(
            title: 'Step 11',
            content: '''
Create the new SecondActivity.java file. (Java file directory :App -> Java-> your package name). Put your class name, followed by clicking OK. 
''',
          ),
          CodeSection(
            title: "SecondActivity.java",
            code: '''
package ganeshannt.frist; 
import android.app.Activity; 
import android.os.Bundle; 
import android.support.annotation.Nullable; 
/** 
* Created by For on 4/14/2017. 
*/ 
public class SecondActivity extends Activity { 
@Override 
protected void onCreate(@Nullable Bundle savedInstanceState) { 
super.onCreate(savedInstanceState); 
setContentView(R.layout.activity_second); 
}

}

''',
          ),
          // third java code
          InfoSection(
            title: 'Step 12',
            content: '''
Repeat the step 11and create ThirdActivity.java. Go to ThirdActivity.java, ''',
          ),
          CodeSection(
            title: 'ThirdActivity.java.',
            code: '''
package ganeshannt.frist; 
import android.app.Activity; 
import android.os.Bundle; 
import android.support.annotation.Nullable; 
/** 
* Created by For on 4/14/2017. 
*/ 
public class ThirdActivity extends Activity { 
@Override 
protected void onCreate(@Nullable Bundle savedInstanceState) { 
super.onCreate(savedInstanceState); 
setContentView(R.layout.activity_third); 
} 
} 

''',
          ),
          InfoSection(
            title: 'Step 13',
            content: '''
Add the code given below into androidminifest.xml within the Application tab. The code given below. 
''',
          ),
          CodeSection(
            title: 'Androidminifest.xml ',
            code: '''
1. <activity android:name=".SecondActivity"></activity> 

2. <activity android:name=".ThirdActivity"></activity>''',
          ),
          OutputButtonWidget(
            gradient: gradient,
            onRunTap: () {
              Get.to(() => MtProg3Output(gradient: gradient));
            },
          ),
        ],
      ),
    );
  }
}
