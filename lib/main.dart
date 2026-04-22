import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(home: Home()));
}

class Home extends StatefulWidget {
  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  DateTime? _dateTime;
  TimeOfDay? _timeOfDay;

  Future<void> getDateTime() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(DateTime.now().year - 20),
      lastDate: DateTime(DateTime.now().year + 5),
    );

    if (date != null) {
      setState(() {
        _dateTime = date;
      });
    }
  }

  Future<void> getTimeOfDay() async {
    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        _timeOfDay = time;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _dateTime == null
                  ? Text("No Date Selected")
                  : Text(
                      "Date: ${_dateTime!.day}/${_dateTime!.month}/${_dateTime!.year}",
                      style: TextStyle(fontSize: 20),
                    ),

              SizedBox(height: 20),

              _timeOfDay == null
                  ? Text("No Time Selected")
                  : Text(
                      "Time: ${_timeOfDay!.format(context)}",
                      style: TextStyle(fontSize: 20),
                    ),

              SizedBox(height: 20),

              ElevatedButton(
                onPressed: getDateTime,
                child: Text("Select Date"),
              ),

              ElevatedButton(
                onPressed: getTimeOfDay,
                child: Text("Select Time"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}