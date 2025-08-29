class Task {
  String title;
  String category;
  bool isDone;

  Task({
    required this.title, 
    this.category = "General", 
    this.isDone = false});
}
