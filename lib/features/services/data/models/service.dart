class ProcessStep {
  final String number;
  final String title;
  final String description;
  final String icon;
  final bool isHighlighted;

  ProcessStep({
    required this.number,
    required this.title,
    required this.description,
    required this.icon,
    this.isHighlighted = false,
  });
}

class Service {
  final String id;
  final String title;
  final String shortDescription;
  final String fullDescription;
  final String image;
  final List<String> pros;
  final List<String> cons;
  final String videoUrl;
  final List<String> relatedImages;
  final String icon;
  final List<ProcessStep> processSteps;

  Service({
    required this.id,
    required this.title,
    required this.shortDescription,
    required this.fullDescription,
    required this.image,
    required this.pros,
    required this.cons,
    required this.videoUrl,
    required this.relatedImages,
    required this.icon,
    required this.processSteps,
  });
}
