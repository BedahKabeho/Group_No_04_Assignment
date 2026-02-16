class Task {
   int taskId;
   String taskName;
   bool isCompleted;

   // final variable cannot be changed after created

   Task({
    required this.taskId,
    required this.taskName,
    this.isCompleted = false,});

//Converting the Task object to a Map<String, dynamic> for JSON serialization
    Map<String, dynamic> toJson(){
      return {
        'taskId' : taskId,
        'taskName' : taskName,
        'isCompleted': isCompleted,
      };
    }

    factory Task.fromJson(Map<String, dynamic> json){
      return Task(
        taskId: json['taskId'],
        taskName: json['taskName'],
        isCompleted: json['isCompleted'] as bool,
      );
    }
}