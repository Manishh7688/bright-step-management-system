import '../models/media_item.dart';

/// Verified real clinic gallery images from https://brightstepschilddevelopmentcentre.com/gallery.php
/// and real educational therapy videos from online platforms (YouTube), plus structured
/// developmental domain growth metrics & care recommendations.
class ClinicMediaData {
  ClinicMediaData._();

  static const List<ClinicPhotoItem> galleryPhotos = [
    ClinicPhotoItem(
      id: 'gal_1',
      title: 'Speech & Articulation Session',
      category: 'Speech Therapy',
      branchName: 'Bhilwara',
      imageUrl:
          'https://brightstepschilddevelopmentcentre.com/assets/img/gallery/WhatsApp%20Image%202026-12-10%20at%201.08.41%20PM.jpeg',
      caption: 'One-on-one guided speech and vocabulary building activity at Bright Steps.',
      capturedDate: 'Dec 2026',
    ),
    ClinicPhotoItem(
      id: 'gal_2',
      title: 'Sensory Integration Playroom',
      category: 'Occupational Therapy',
      branchName: 'Bhilwara',
      imageUrl:
          'https://brightstepschilddevelopmentcentre.com/assets/img/gallery/WhatsApp%20Image%202026-12-10%20at%201.08.41%20PM%20%281%29.jpeg',
      caption: 'Structured sensory-motor gym supporting balance, posture, and coordination.',
      capturedDate: 'Dec 2026',
    ),
    ClinicPhotoItem(
      id: 'gal_3',
      title: 'Fine Motor & Cognitive Learning',
      category: 'Early Intervention',
      branchName: 'Pali',
      imageUrl:
          'https://brightstepschilddevelopmentcentre.com/assets/img/gallery/WhatsApp%20Image%202026-12-10%20at%201.08.41%20PM%20%282%29.jpeg',
      caption: 'Hands-on tactile tabletop activities strengthening pincer grip and focus.',
      capturedDate: 'Dec 2026',
    ),
    ClinicPhotoItem(
      id: 'gal_4',
      title: 'Interactive Communication Practice',
      category: 'Speech Therapy',
      branchName: 'Bhilwara',
      imageUrl:
          'https://brightstepschilddevelopmentcentre.com/assets/img/gallery/WhatsApp%20Image%202026-12-10%20at%201.08.42%20PM%20%281%29.jpeg',
      caption: 'Visual cue cards and play-based language elicitation with our therapists.',
      capturedDate: 'Dec 2026',
    ),
    ClinicPhotoItem(
      id: 'gal_5',
      title: 'ABA & Behavioral Skill Building',
      category: 'ABA Therapy',
      branchName: 'Ajmer',
      imageUrl:
          'https://brightstepschilddevelopmentcentre.com/assets/img/gallery/WhatsApp%20Image%202026-12-10%20at%201.08.42%20PM%20%282%29.jpeg',
      caption: 'Positive reinforcement routines designed for social and daily-living milestones.',
      capturedDate: 'Dec 2026',
    ),
    ClinicPhotoItem(
      id: 'gal_6',
      title: 'Child-Friendly Therapy Environment',
      category: 'Clinic Spaces',
      branchName: 'Bhilwara',
      imageUrl:
          'https://brightstepschilddevelopmentcentre.com/assets/img/gallery/WhatsApp%20Image%202026-12-10%20at%201.08.42%20PM.jpeg',
      caption: 'Bright, welcoming therapy suites tailored for calm and focused learning.',
      capturedDate: 'Dec 2026',
    ),
    ClinicPhotoItem(
      id: 'gal_7',
      title: 'Gross Motor Balance & Coordination',
      category: 'Occupational Therapy',
      branchName: 'Pali',
      imageUrl:
          'https://brightstepschilddevelopmentcentre.com/assets/img/gallery/WhatsApp%20Image%202026-09-15%20at%2010.17.52%20AM.jpeg',
      caption: 'Guided physical play helping children build core strength and spatial confidence.',
      capturedDate: 'Sep 2026',
    ),
    ClinicPhotoItem(
      id: 'gal_8',
      title: 'Special Education Readiness',
      category: 'Early Intervention',
      branchName: 'Bhilwara',
      imageUrl:
          'https://brightstepschilddevelopmentcentre.com/assets/img/gallery/WhatsApp%20Image%202026-09-15%20at%2010.17.53%20AM%20%281%29.jpeg',
      caption: 'Pre-academic sorting, sequencing, and classroom readiness exercises.',
      capturedDate: 'Sep 2026',
    ),
    ClinicPhotoItem(
      id: 'gal_9',
      title: 'Parent-Therapist Collaboration',
      category: 'Events & Activities',
      branchName: 'Bhilwara',
      imageUrl:
          'https://brightstepschilddevelopmentcentre.com/assets/img/gallery/WhatsApp%20Image%202026-09-15%20at%2010.17.53%20AM.jpeg',
      caption: 'Family-centered review moments sharing practical home carryover strategies.',
      capturedDate: 'Sep 2026',
    ),
    ClinicPhotoItem(
      id: 'gal_10',
      title: 'Sensory Play & Exploration',
      category: 'Occupational Therapy',
      branchName: 'Ajmer',
      imageUrl:
          'https://brightstepschilddevelopmentcentre.com/assets/img/gallery/WhatsApp%20Image%202026-09-15%20at%2010.17.54%20AM%20%281%29.jpeg',
      caption: 'Multi-sensory stations encouraging tactile tolerance and bilateral hand use.',
      capturedDate: 'Sep 2026',
    ),
    ClinicPhotoItem(
      id: 'gal_11',
      title: 'Small-Group Social Interaction',
      category: 'Events & Activities',
      branchName: 'Pali',
      imageUrl:
          'https://brightstepschilddevelopmentcentre.com/assets/img/gallery/WhatsApp%20Image%202026-09-15%20at%2010.17.54%20AM%20%282%29.jpeg',
      caption: 'Turn-taking, peer communication, and shared attention activities.',
      capturedDate: 'Sep 2026',
    ),
    ClinicPhotoItem(
      id: 'gal_12',
      title: 'Bright Steps Therapy Equipment',
      category: 'Clinic Spaces',
      branchName: 'Bhilwara',
      imageUrl:
          'https://brightstepschilddevelopmentcentre.com/assets/img/gallery/WhatsApp%20Image%202026-09-15%20at%2010.17.54%20AM.jpeg',
      caption: 'Dedicated pediatric rehabilitation tools supporting individualized therapy plans.',
      capturedDate: 'Sep 2026',
    ),
  ];

  static const List<TherapyVideoItem> therapyVideos = [
    TherapyVideoItem(
      id: 'vid_1',
      title: 'Speech Therapy for Kids: How to Encourage First Words',
      category: 'Speech Therapy',
      channelName: 'Narayana Nethralaya Clinical SLP',
      duration: '08:15',
      youtubeId: '8hhCOkTj2Jk',
      videoUrl: 'https://www.youtube.com/watch?v=8hhCOkTj2Jk',
      thumbnailUrl: 'https://img.youtube.com/vi/8hhCOkTj2Jk/hqdefault.jpg',
      summary:
          'Practical speech-language pathologist guidance on stimulating expressive speech through everyday play and responsive parent interaction.',
      homePracticeTips: [
        'Get down to eye level and wait 5 seconds after modeling a word.',
        'Pair daily routines (bath, mealtime) with clear 2-word phrases.',
        'Celebrate communicative attempts with immediate natural feedback.',
      ],
    ),
    TherapyVideoItem(
      id: 'vid_2',
      title: 'Occupational Therapy for Kids: Fine Motor & Sensory Skills',
      category: 'Occupational Therapy',
      channelName: 'Twinkl Educational Therapy',
      duration: '04:10',
      youtubeId: '6kJs5ygTTWU',
      videoUrl: 'https://www.youtube.com/watch?v=6kJs5ygTTWU',
      thumbnailUrl: 'https://img.youtube.com/vi/6kJs5ygTTWU/hqdefault.jpg',
      summary:
          'Explains how pediatric occupational therapy builds everyday independence through fine motor coordination, hand strength, and sensory regulation.',
      homePracticeTips: [
        'Practice clothespin, bead-threading, or clay pinching for 10 mins daily.',
        'Offer structured movement breaks before seated tabletop tasks.',
        'Break dressing and self-care tasks into small visual steps.',
      ],
    ),
    TherapyVideoItem(
      id: 'vid_3',
      title: 'The 5 Pillars for Early Intervention at Home',
      category: 'Early Intervention',
      channelName: 'Silvia Angel Education',
      duration: '11:20',
      youtubeId: '-_iwpMbBU24',
      videoUrl: 'https://www.youtube.com/watch?v=-_iwpMbBU24',
      thumbnailUrl: 'https://img.youtube.com/vi/-_iwpMbBU24/hqdefault.jpg',
      summary:
          'Family-centered framework showing how consistent home routines multiply the impact of clinic-based developmental therapy sessions.',
      homePracticeTips: [
        'Embed therapy goals into existing play rather than rigid drills.',
        'Keep visual schedules visible for smoother daily transitions.',
        'Share short 30-second home progress clips with your therapist.',
      ],
    ),
    TherapyVideoItem(
      id: 'vid_4',
      title: 'First Steps: Early Intervention and Daily Routines',
      category: 'Early Intervention',
      channelName: 'Surrey Place',
      duration: '09:45',
      youtubeId: 'AaJvmse6Q1k',
      videoUrl: 'https://www.youtube.com/watch?v=AaJvmse6Q1k',
      thumbnailUrl: 'https://img.youtube.com/vi/AaJvmse6Q1k/hqdefault.jpg',
      summary:
          'Demonstrates how parents and therapists collaborate to weave communication, imitation, and social engagement into everyday family routines.',
      homePracticeTips: [
        'Follow your child’s lead during play before introducing a new cue.',
        'Use consistent song or gesture cues for routine transitions.',
        'Note one small daily win in your parent log before each session.',
      ],
    ),
    TherapyVideoItem(
      id: 'vid_5',
      title: 'Oral Motor Exercises & Speech Techniques for Kids',
      category: 'Speech Therapy',
      channelName: 'KDSP Therapy Series',
      duration: '07:30',
      youtubeId: '4qnCwyI0Wp4',
      videoUrl: 'https://www.youtube.com/watch?v=4qnCwyI0Wp4',
      thumbnailUrl: 'https://img.youtube.com/vi/4qnCwyI0Wp4/hqdefault.jpg',
      summary:
          'Step-by-step oral motor awareness and speech-readiness activities designed to support clearer articulation and feeding coordination.',
      homePracticeTips: [
        'Use fun mirror play for lip-rounding and blowing bubbles.',
        'Practice straw drinking games as advised by your SLP.',
        'Keep sessions playful and stop before fatigue sets in.',
      ],
    ),
  ];

  static const List<DomainProgressMetric> sampleChildDomains = [
    DomainProgressMetric(
      domain: 'Speech & Expressive Language',
      subtitle: '2-word requests, picture naming & articulation clarity',
      baselinePercent: 32,
      currentPercent: 64,
      therapistNote: 'Consistent spontaneous naming during structured play',
    ),
    DomainProgressMetric(
      domain: 'Fine & Gross Motor Skills',
      subtitle: 'Pincer grip, bilateral hand coordination & balance',
      baselinePercent: 45,
      currentPercent: 72,
      therapistNote: 'Improved pegboard precision and stair-stepping stability',
    ),
    DomainProgressMetric(
      domain: 'Social & Peer Interaction',
      subtitle: 'Joint attention, eye contact & turn-taking routines',
      baselinePercent: 38,
      currentPercent: 61,
      therapistNote: 'Engages in 3-turn ball & puzzle exchanges with cues',
    ),
    DomainProgressMetric(
      domain: 'Attention & Task Focus',
      subtitle: 'Seated engagement & multi-step instruction follow-through',
      baselinePercent: 40,
      currentPercent: 68,
      therapistNote: 'Sustains 12-minute tabletop activity with visual timer',
    ),
    DomainProgressMetric(
      domain: 'Sensory & Emotional Regulation',
      subtitle: 'Transition calmness & tactile comfort during sessions',
      baselinePercent: 50,
      currentPercent: 78,
      therapistNote: 'Responds well to 2-minute countdown before activity switch',
    ),
  ];

  static const List<CareRecommendation> careRecommendations = [
    CareRecommendation(
      id: 'rec_1',
      title: 'Daily 10-Min Picture-Card Speech Modeling',
      priority: 'High',
      domain: 'Speech Therapy',
      actionStep:
          'Model 2-word action phrases ("open box", "more bubbles") during evening play and pause 5 seconds for imitation.',
      audience: 'Both',
    ),
    CareRecommendation(
      id: 'rec_2',
      title: 'Pre-Session Sensory Warm-Up Routine',
      priority: 'Medium',
      domain: 'Occupational Therapy',
      actionStep:
          'Include 5 minutes of heavy-work push/pull play before fine-motor writing or puzzle practice.',
      audience: 'Therapist',
    ),
    CareRecommendation(
      id: 'rec_3',
      title: 'Visual Transition Timer for Routine Changes',
      priority: 'Routine',
      domain: 'Early Intervention',
      actionStep:
          'Use a 2-minute visual countdown card when moving from free play to tabletop tasks at home and clinic.',
      audience: 'Parent',
    ),
  ];
}
