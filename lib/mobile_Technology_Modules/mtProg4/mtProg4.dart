import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/code_Block_widget.dart';
import 'package:academic_project/Utils/widgets/output_Button_widget.dart';
import 'package:academic_project/Utils/widgets/programInfo_widget.dart';
import 'package:academic_project/mobile_Technology_Modules/mtProg4/mtProg4_output.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MtProg4 extends StatelessWidget {
  final Gradient gradient;

  const MtProg4({super.key, required this.gradient});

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
          "Program 4",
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
            content: "To create an app to pickup orders using Android studio.",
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
            title: 'activity_main.xml',
            code: ''' 
<?xml version="1.0" encoding="utf-8"?>
<android.support.constraint.ConstraintLayout xmlns:android="ht
tp://schemas.android.com/apk/res/android"
xmlns:app="http://schemas.android.com/apk/res-auto"
xmlns:tools="http://schemas.android.com/tools"
android:layout_width="match_parent"
android:layout_height="match_parent"
tools:context="example.javatpoint.com.checkbox.MainActivity">

<CheckBox
android:id="@+id/checkBox"
android:layout_width="wrap_content"
android:layout_height="wrap_content"
android:layout_marginLeft="144dp"
android:layout_marginTop="68dp"
android:text="Pizza"
app:layout_constraintStart_toStartOf="parent"
app:layout_constraintTop_toTopOf="parent" />
<CheckBox


android:id="@+id/checkBox2"
android:layout_width="wrap_content"
android:layout_height="wrap_content"
android:layout_marginLeft="144dp"
android:layout_marginTop="28dp"
android:text="Coffee"
app:layout_constraintStart_toStartOf="parent"
app:layout_constraintTop_toBottomOf="@+id/checkBox" />
<CheckBox
android:id="@+id/checkBox3"
android:layout_width="wrap_content"
android:layout_height="wrap_content"
android:layout_marginLeft="144dp"
android:layout_marginTop="28dp"
android:text="Burger"
app:layout_constraintStart_toStartOf="parent"
app:layout_constraintTop_toBottomOf="@+id/checkBox2" />
<Button
android:id="@+id/button"
android:layout_width="wrap_content"
android:layout_height="wrap_content"
android:layout_marginLeft="144dp"
android:layout_marginTop="184dp"
android:text="Order"
app:layout_constraintStart_toStartOf="parent"
app:layout_constraintTop_toBottomOf="@+id/checkBox3" />

</android.support.constraint.ConstraintLayout>
           ''',
          ),
          CodeSection(
            title: 'MainActivity.java',
            code: '''
package example.javatpoint.com.checkbox;
import android.support.v7.app.AppCompatActivity;
import android.os.Bundle;
import android.view.View;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.Toast;
public class MainActivity extends AppCompatActivity {
CheckBox pizza,coffe,burger;
Button buttonOrder;
@Override

22

protected void onCreate(Bundle savedInstanceState) {
super.onCreate(savedInstanceState);
setContentView(R.layout.activity_main);
addListenerOnButtonClick();
}
public void addListenerOnButtonClick(){

//Getting instance of CheckBoxes and Button from the a

ctivty_main.xml file
pizza=(CheckBox)findViewById(R.id.checkBox);
coffe=(CheckBox)findViewById(R.id.checkBox2);
burger=(CheckBox)findViewById(R.id.checkBox3);
buttonOrder=(Button)findViewById(R.id.button);
//Applying the Listener on the Button click
buttonOrder.setOnClickListener(new View.OnClickListener(){

@Override
public void onClick(View view) {
int totalamount=0;
StringBuilder result=new StringBuilder();
result.append("Selected Items:");
if(pizza.isChecked()){
result.append("\nPizza 100Rs");
totalamount+=100;
}
if(coffe.isChecked()){
result.append("\nCoffe 50Rs");
totalamount+=50;
}
if(burger.isChecked()){
result.append("\nBurger 120Rs");
totalamount+=120;
}
result.append("\nTotal: "+totalamount+"Rs");
//Displaying the message on the toast
Toast.makeText(getApplicationContext(), result.toSt

ring(), Toast.LENGTH_LONG).show();

}
});
}
}
''',
          ),
          OutputButtonWidget(
            gradient: gradient,
            onRunTap: () {
              Get.to(() => MtProg4Output(gradient: gradient));
            },
          ),
        ],
      ),
    );
  }
}
