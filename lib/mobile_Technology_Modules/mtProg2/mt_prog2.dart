import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/code_Block_widget.dart';
import 'package:academic_project/Utils/widgets/output_Button_widget.dart';
import 'package:academic_project/Utils/widgets/programInfo_widget.dart';
import 'package:academic_project/mobile_Technology_Modules/mtProg2/mtprog2_output.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MtProg2 extends StatelessWidget {
  final Gradient gradient;

  const MtProg2({super.key, required this.gradient});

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
          "Program 2",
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
            content: "To create an app to perform Arithmetic operations.",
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
Step 7: Then click the “Run” button or press shift+f10 to run the project. Choose the
“Virtual machine” option and click ok.
''',
          ),

          CodeSection(
            code: ''' 
package org.geeksforgeeks.addtwonumbers;
import android.support.v7.app.AppCompatActivity;
import android.os.Bundle;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.TextView;
public class MainActivity extends AppCompatActivity {
// define the global variable
// variable number1, number2 for input input number
// Add_button, result textView
EditText number1;
EditText number2;
Button Add_button;
TextView result;
int ans=0;
@Override
protected void onCreate(Bundle savedInstanceState) {
super.onCreate(savedInstanceState);
setContentView(R.layout.activity_main);
// by ID we can use each component which id is assign in xml file
number1=(EditText) findViewById(R.id.editText_first_no);
number2=(EditText) findViewById(R.id.editText_second_no);
Add_button=(Button) findViewById(R.id.add_button);
result = (TextView) findViewById(R.id.textView_answer);
// Add_button add clicklistener
Add_button.setOnClickListener(new View.OnClickListener() {
public void onClick(View v) {
// num1 or num2 double type
// get data which is in edittext, convert it to string
// using parse Double convert it to Double type
double num1 =

Double.parseDouble(number1.getText().toString());

double num2 =

Double.parseDouble(number2.getText().toString());
// add both number and store it to sum
double sum = num1 + num2;
// set it ot result textview
result.setText(Double.toString(sum));
}
});

9

}
}
           ''',
            title: 'MainActivity.java ( CODE )',
          ),
          CodeSection(
            title: 'activity_main.xml (Layout File)',
            code: '''
<!--The activity_main.xml is a layout file
an XML-based layout is a file that defines
the different widgets to be used in the UI
and the relations between those widgets
and their containers. -->

<?xml version="1.0" encoding="utf-8"?>
<RelativeLayout xmlns:android="http://schemas.android.com/apk/res/android"
xmlns:app="http://schemas.android.com/apk/res-auto"
xmlns:tools="http://schemas.android.com/tools"
android:layout_width="match_parent"
android:layout_height="match_parent"
tools:context=".MainActivity"
tools:layout_editor_absoluteY="81dp">
<!-- Text view for result view-->
<TextView
android:id="@+id/textView_answer"
android:layout_width="100dp"
android:layout_height="25dp"
android:layout_marginLeft="130dp"
android:layout_marginTop="300dp"

7

android:text="0"
android:textSize="20dp"
android:textStyle="bold" />
<!--take the input first number-->
<EditText
android:id="@+id/editText_first_no"
android:layout_width="150dp"
android:layout_height="40dp"
android:layout_marginLeft="200dp"
android:layout_marginTop="40dp"
android:inputType="number" />
<!-- for messege input first number-->
<TextView
android:id="@+id/textView_first_no"
android:layout_width="150dp"
android:layout_height="25dp"
android:layout_marginLeft="10dp"
android:layout_marginTop="50dp"
android:text="First number"
android:textSize="20dp" />
<!--view messege -->
<TextView
android:id="@+id/textView_second_no"
android:layout_width="150dp"
android:layout_height="25dp"
android:layout_marginLeft="10dp"
android:layout_marginTop="100dp"
android:text="Second number"
android:textSize="20dp" />
<!-- take input for second number -->
<EditText
android:id="@+id/editText_second_no"
android:layout_width="150dp"
android:layout_height="40dp"
android:layout_marginLeft="200dp"
android:layout_marginTop="90dp"
android:inputType="number"
tools:ignore="MissingConstraints" />
<!-- button for run add logic and view result -->
<Button
android:id="@+id/add_button"
android:layout_width="100dp"
android:layout_height="50dp"
android:layout_marginLeft="110dp"
android:layout_marginTop="200dp"
android:text="ADD" />
</RelativeLayout>
''',
          ),
          OutputButtonWidget(
            gradient: gradient,
            onRunTap: () {
              Get.to(() => MtProg2Output(gradient: gradient));
            },
          ),
        ],
      ),
    );
  }
}
