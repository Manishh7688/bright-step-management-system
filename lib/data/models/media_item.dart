class ClinicPhotoItem {
  final String id;
  final String title;
  final String category;
  final String branchName;
  final String imageUrl;
  final String caption;
  final String capturedDate;

  const ClinicPhotoItem({
    required this.id,
    required this.title,
    required this.category,
    required this.branchName,
    required this.imageUrl,
    required this.caption,
    required this.capturedDate,
  });
}

class TherapyVideoItem {
  final String id;
  final String title;
  final String category;
  final String channelName;
  final String duration;
  final String youtubeId;
  final String videoUrl;
  final String thumbnailUrl;
  final String summary;
  final List<String> homePracticeTips;
  final bool forParents;

  const TherapyVideoItem({
    required this.id,
    required this.title,
    required this.category,
    required this.channelName,
    required this.duration,
    required this.youtubeId,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.summary,
    required this.homePracticeTips,
    this.forParents = true,
  });
}

class DomainProgressMetric {
  final String domain;
  final String subtitle;
  final int baselinePercent;
  final int currentPercent;
  final String therapistNote;

  const DomainProgressMetric({
    required this.domain,
    required this.subtitle,
    required this.baselinePercent,
    required this.currentPercent,
    required this.therapistNote,
  });

  int get delta => currentPercent - baselinePercent;
}

class CareRecommendation {
  final String id;
  final String title;
  final String priority; // High, Medium, Routine
  final String domain;
  final String actionStep;
  final String audience; // Therapist, Parent, Both

  const CareRecommendation({
    required this.id,
    required this.title,
    required this.priority,
    required this.domain,
    required this.actionStep,
    required this.audience,
  });
}
