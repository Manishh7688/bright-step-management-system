import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/responsive/responsive_layout.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/care_insights_widgets.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/mock/clinic_media_data.dart';

class GalleryVideosScreen extends StatefulWidget {
  const GalleryVideosScreen({super.key});

  @override
  State<GalleryVideosScreen> createState() => _GalleryVideosScreenState();
}

class _GalleryVideosScreenState extends State<GalleryVideosScreen> {
  String _photoCategory = 'All';
  String _videoCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final pad = ResponsiveLayout.pagePadding(context);
    final photoCols = ResponsiveLayout.gridColumns(context, mobile: 1, tablet: 2, desktop: 4);
    final videoCols = ResponsiveLayout.gridColumns(context, mobile: 1, tablet: 2, desktop: 3);

    final photoCategories = [
      'All',
      ...ClinicMediaData.galleryPhotos.map((p) => p.category).toSet(),
    ];
    final videoCategories = [
      'All',
      ...ClinicMediaData.therapyVideos.map((v) => v.category).toSet(),
    ];

    final filteredPhotos = _photoCategory == 'All'
        ? ClinicMediaData.galleryPhotos
        : ClinicMediaData.galleryPhotos.where((p) => p.category == _photoCategory).toList();
    final filteredVideos = _videoCategory == 'All'
        ? ClinicMediaData.therapyVideos
        : ClinicMediaData.therapyVideos.where((v) => v.category == _videoCategory).toList();

    return AppShell(
      title: 'Clinic Gallery & Therapy Videos',
      child: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            Container(
              color: Theme.of(context).cardColor,
              child: const TabBar(
                tabs: [
                  Tab(icon: Icon(Icons.photo_library_outlined), text: 'Clinic Photo Gallery'),
                  Tab(icon: Icon(Icons.ondemand_video_outlined), text: 'Guided Therapy Videos'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Tab 1: Clinic Gallery
                  SingleChildScrollView(
                    padding: EdgeInsets.all(pad),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          title: 'Moments From Bright Steps Centres',
                          subtitle:
                              'Real clinic sessions, sensory playrooms, and events from ${AppConstants.galleryUrl}',
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: photoCategories.map((cat) {
                            return ChoiceChip(
                              label: Text(cat),
                              selected: _photoCategory == cat,
                              onSelected: (_) => setState(() => _photoCategory = cat),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredPhotos.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: photoCols,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            childAspectRatio: 0.92,
                          ),
                          itemBuilder: (context, index) {
                            final photo = filteredPhotos[index];
                            return Card(
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => showClinicPhotoDialog(context, photo),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          CachedNetworkImage(
                                            imageUrl: photo.imageUrl,
                                            fit: BoxFit.cover,
                                            placeholder: (_, __) => Container(
                                              color: AppColors.primaryLight,
                                              child: const Center(
                                                child: CircularProgressIndicator(strokeWidth: 2),
                                              ),
                                            ),
                                            errorWidget: (_, __, ___) => Container(
                                              color: AppColors.secondaryLight,
                                              child: const Icon(
                                                Icons.photo_outlined,
                                                color: AppColors.secondary,
                                                size: 36,
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 10,
                                            left: 10,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.secondary.withValues(alpha: 0.88),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                photo.branchName,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            photo.title,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13.5,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            photo.caption,
                                            style: Theme.of(context).textTheme.bodySmall,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // Tab 2: Therapy Videos
                  SingleChildScrollView(
                    padding: EdgeInsets.all(pad),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(
                          title: 'Curated Pediatric Therapy Video Library',
                          subtitle:
                              'Evidence-informed speech, occupational, and early-intervention guidance from verified online educators',
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: videoCategories.map((cat) {
                            return ChoiceChip(
                              label: Text(cat),
                              selected: _videoCategory == cat,
                              onSelected: (_) => setState(() => _videoCategory = cat),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredVideos.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: videoCols,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.9,
                          ),
                          itemBuilder: (context, index) {
                            final video = filteredVideos[index];
                            return Card(
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => showTherapyVideoDialog(context, video),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AspectRatio(
                                      aspectRatio: 16 / 9,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          CachedNetworkImage(
                                            imageUrl: video.thumbnailUrl,
                                            fit: BoxFit.cover,
                                            placeholder: (_, __) => Container(
                                              color: AppColors.secondaryLight,
                                              child: const Center(
                                                child: CircularProgressIndicator(strokeWidth: 2),
                                              ),
                                            ),
                                            errorWidget: (_, __, ___) => Container(
                                              color: AppColors.secondary,
                                              child: const Icon(
                                                Icons.ondemand_video,
                                                color: Colors.white,
                                                size: 36,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            color: Colors.black.withValues(alpha: 0.22),
                                            child: const Center(
                                              child: CircleAvatar(
                                                radius: 22,
                                                backgroundColor: AppColors.accent,
                                                child: Icon(
                                                  Icons.play_arrow,
                                                  color: Colors.white,
                                                  size: 28,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            right: 10,
                                            bottom: 10,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.black.withValues(alpha: 0.78),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                video.duration,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            StatusBadge(
                                              label: video.category,
                                              tone: BadgeTone.info,
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              video.title,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 14,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 6),
                                            Expanded(
                                              child: Text(
                                                video.summary,
                                                style: Theme.of(context).textTheme.bodySmall,
                                                maxLines: 3,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Text(
                                              video.channelName,
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.primary,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
