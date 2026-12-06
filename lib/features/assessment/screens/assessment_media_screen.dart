import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../providers/assessment_intake_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../shared/widgets/figma_page_header.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/responsive_scaffold.dart';

class AssessmentMediaScreen extends StatefulWidget {
  final IntakeMediaKind kind;

  const AssessmentMediaScreen({super.key, required this.kind});

  @override
  State<AssessmentMediaScreen> createState() => _AssessmentMediaScreenState();
}

class _AssessmentMediaScreenState extends State<AssessmentMediaScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  bool _isPicking = false;
  String? _pickerError;
  String? _selectedCategory;

  static const _videoCategories = [
    'Social interaction',
    'Response to name',
    'Eye contact & shared attention',
    'Play & objects',
    'Gestures & communication',
    'Familiar environments',
  ];

  static const _audioCategories = [
    'Speech & vocalisation',
    'Response to verbal instructions',
    'Communication attempts',
    'Repeated words or sounds',
    'Non-verbal communication',
  ];

  String get _title => switch (widget.kind) {
    IntakeMediaKind.image => 'Images & observations',
    IntakeMediaKind.video => 'Video observations',
    IntakeMediaKind.audio => 'Voice & speech samples',
  };

  String get _description => switch (widget.kind) {
    IntakeMediaKind.image =>
      'Choose photos that help explain an observation you would like to share.',
    IntakeMediaKind.video =>
      'Select a short clip that shows an everyday moment you would like to discuss.',
    IntakeMediaKind.audio =>
      'Choose an existing recording that may help describe your child’s communication.',
  };

  String get _buttonLabel => switch (widget.kind) {
    IntakeMediaKind.image => 'Upload Image',
    IntakeMediaKind.video => 'Choose video from gallery',
    IntakeMediaKind.audio => 'Choose audio files',
  };

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().activeProfile;
    final intake = context.watch<AssessmentIntakeProvider>();

    if (profile == null) {
      return Scaffold(
        body: SafeArea(
          child: ResponsiveContainer(
            padding: AppSpacing.screenPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FigmaPageHeader(
                  sectionTag: 'OBSERVATIONS',
                  title: _title,
                  subtitle: 'A child profile is needed to save selections.',
                  showBack: true,
                  onBack: () => context.go('/assessments'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final profileId = profile.id;
    final files = intake.mediaFor(profileId, widget.kind);
    final categories = widget.kind == IntakeMediaKind.video
        ? _videoCategories
        : _audioCategories;
    _selectedCategory ??= categories.firstOrNull;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: ResponsiveContainer(
                  maxWidth: 700,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.horizontalPadding,
                    vertical: AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FigmaPageHeader(
                        sectionTag: 'OBSERVATIONS',
                        title: _title,
                        subtitle: _description,
                        showBack: true,
                        onBack: () => context.go('/assessments'),
                      ),
                      const SizedBox(height: 16),
                      _LocalOnlyNotice(kind: widget.kind),
                      if (categories.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          widget.kind == IntakeMediaKind.video
                              ? 'What would you like to show?'
                              : 'What would you like to share?',
                          style: AppTypography.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: categories
                              .map(
                                (category) => ChoiceChip(
                                  label: Text(category),
                                  selected: _selectedCategory == category,
                                  onSelected: (_) => setState(
                                    () => _selectedCategory = category,
                                  ),
                                  selectedColor: AppColors.mintSage,
                                  side: BorderSide(
                                    color: _selectedCategory == category
                                        ? AppColors.forestGreen
                                        : AppColors.border,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _isPicking
                              ? null
                              : () => _pickFiles(profileId),
                          icon: _isPicking
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(_pickerIcon),
                          label: Text(
                            _isPicking ? 'Preparing selection…' : _buttonLabel,
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.forestGreen,
                            foregroundColor: AppColors.white,
                            minimumSize: const Size.fromHeight(54),
                            textStyle: AppTypography.button,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      if (widget.kind == IntakeMediaKind.image) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _isPicking
                                ? null
                                : () => _captureImage(profileId),
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text('Take a photo'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.obsidian,
                              minimumSize: const Size.fromHeight(52),
                              side: const BorderSide(
                                color: AppColors.obsidian,
                                width: 1.2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (_pickerError != null) ...[
                        const SizedBox(height: 9),
                        Text(
                          _pickerError!,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                      if (widget.kind == IntakeMediaKind.audio) ...[
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: null,
                          icon: const Icon(Icons.mic_none_rounded),
                          label: const Text('Record a sample · Coming soon'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(50),
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              files.isEmpty
                                  ? 'Your selections'
                                  : 'Your selections (${files.length})',
                              style: AppTypography.headingSmall,
                            ),
                          ),
                          if (files.isNotEmpty)
                            Text(
                              'Kept on this device',
                              style: AppTypography.caption,
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (files.isEmpty)
                        _EmptyMediaState(kind: widget.kind)
                      else if (widget.kind == IntakeMediaKind.image)
                        _ImageGrid(
                          files: files,
                          onRemove: (index) =>
                              intake.removeMedia(profileId, widget.kind, index),
                          onReplace: (index) => _replaceFile(profileId, index),
                        )
                      else
                        Column(
                          children: [
                            for (var index = 0; index < files.length; index++)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: widget.kind == IntakeMediaKind.video
                                    ? _VideoMediaCard(
                                        item: files[index],
                                        onRemove: () => intake.removeMedia(
                                          profileId,
                                          widget.kind,
                                          index,
                                        ),
                                        onReplace: () =>
                                            _replaceFile(profileId, index),
                                      )
                                    : _AudioMediaCard(
                                        item: files[index],
                                        onRemove: () => intake.removeMedia(
                                          profileId,
                                          widget.kind,
                                          index,
                                        ),
                                        onReplace: () =>
                                            _replaceFile(profileId, index),
                                      ),
                              ),
                          ],
                        ),
                      const SizedBox(height: 18),
                      Text('Optional note', style: AppTypography.headingSmall),
                      const SizedBox(height: 4),
                      Text(
                        'Add a little context for yourself. This stays on this device.',
                        style: AppTypography.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: ValueKey('${widget.kind.name}_note'),
                        initialValue: intake.mediaNote(profileId, widget.kind),
                        onChanged: (note) =>
                            intake.setMediaNote(profileId, widget.kind, note),
                        minLines: 2,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: 'Add an observation (optional)',
                          filled: true,
                          fillColor: AppColors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        label: 'Save this section on this device',
                        icon: Icons.save_outlined,
                        onPressed: files.isEmpty
                            ? null
                            : () {
                                intake.markMediaReviewed(
                                  profileId,
                                  widget.kind,
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Selections saved on this device. Nothing was uploaded.',
                                    ),
                                  ),
                                );
                                context.go('/assessments');
                              },
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData get _pickerIcon => switch (widget.kind) {
    IntakeMediaKind.image => Icons.add_photo_alternate_outlined,
    IntakeMediaKind.video => Icons.video_library_outlined,
    IntakeMediaKind.audio => Icons.audio_file_outlined,
  };

  Future<void> _pickFiles(String profileId) async {
    setState(() {
      _isPicking = true;
      _pickerError = null;
    });

    try {
      final intake = context.read<AssessmentIntakeProvider>();
      switch (widget.kind) {
        case IntakeMediaKind.image:
          final files = await _imagePicker.pickMultiImage(
            requestFullMetadata: false,
          );
          final items = await Future.wait(
            files.map((file) async {
              return IntakeMediaItem(
                path: file.path,
                name: file.name,
                sizeInBytes: await file.length(),
              );
            }),
          );
          intake.addMedia(profileId, widget.kind, items);
        case IntakeMediaKind.video:
          final files = await _imagePicker.pickMultiVideo();
          final items = await Future.wait(
            files.map((file) async {
              return IntakeMediaItem(
                path: file.path,
                name: file.name,
                sizeInBytes: await file.length(),
                category: _selectedCategory ?? _videoCategories.first,
              );
            }),
          );
          intake.addMedia(profileId, widget.kind, items);
        case IntakeMediaKind.audio:
          final files = await FilePicker.pickFiles(type: FileType.audio);
          if (files.isNotEmpty) {
            intake.addMedia(profileId, widget.kind, await _audioItems(files));
          }
      }
    } on PlatformException catch (error) {
      if (mounted) {
        setState(() {
          _pickerError =
              error.message ??
              'The device could not open this picker. Please try again.';
        });
      }
    } on FileSystemException catch (error) {
      if (mounted) setState(() => _pickerError = error.message);
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  Future<void> _replaceFile(String profileId, int index) async {
    setState(() {
      _isPicking = true;
      _pickerError = null;
    });
    try {
      final intake = context.read<AssessmentIntakeProvider>();
      switch (widget.kind) {
        case IntakeMediaKind.image:
          final file = await _imagePicker.pickImage(
            source: ImageSource.gallery,
            requestFullMetadata: false,
          );
          if (file != null) {
            intake.replaceMedia(
              profileId,
              widget.kind,
              index,
              IntakeMediaItem(
                path: file.path,
                name: file.name,
                sizeInBytes: await file.length(),
              ),
            );
          }
        case IntakeMediaKind.video:
          final file = await _imagePicker.pickVideo(
            source: ImageSource.gallery,
          );
          if (file != null) {
            intake.replaceMedia(
              profileId,
              widget.kind,
              index,
              IntakeMediaItem(
                path: file.path,
                name: file.name,
                sizeInBytes: await file.length(),
                category: _selectedCategory ?? _videoCategories.first,
              ),
            );
          }
        case IntakeMediaKind.audio:
          final file = await FilePicker.pickFile(type: FileType.audio);
          if (file != null) {
            intake.replaceMedia(
              profileId,
              widget.kind,
              index,
              (await _audioItems([file])).single,
            );
          }
      }
    } on PlatformException catch (error) {
      if (mounted) {
        setState(() {
          _pickerError =
              error.message ??
              'The device could not open this picker. Please try again.';
        });
      }
    } on FileSystemException catch (error) {
      if (mounted) setState(() => _pickerError = error.message);
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  Future<void> _captureImage(String profileId) async {
    setState(() {
      _isPicking = true;
      _pickerError = null;
    });
    try {
      final intake = context.read<AssessmentIntakeProvider>();
      final file = await _imagePicker.pickImage(
        source: ImageSource.camera,
        requestFullMetadata: false,
      );
      if (file != null) {
        intake.addMedia(profileId, IntakeMediaKind.image, [
          IntakeMediaItem(
            path: file.path,
            name: file.name,
            sizeInBytes: await file.length(),
          ),
        ]);
      }
    } on PlatformException catch (error) {
      if (mounted) {
        setState(() {
          _pickerError =
              error.message ??
              'The camera could not be opened. Please try again.';
        });
      }
    } on FileSystemException catch (error) {
      if (mounted) setState(() => _pickerError = error.message);
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  Future<List<IntakeMediaItem>> _audioItems(List<PlatformFile> files) async {
    final items = <IntakeMediaItem>[];
    for (final file in files) {
      final path = file.path ?? '';
      final bytes = path.isEmpty ? await file.readAsBytes() : null;
      final sizeInBytes = await file.length() ?? bytes?.length ?? 0;
      items.add(
        IntakeMediaItem(
          path: path,
          name: file.name,
          sizeInBytes: sizeInBytes,
          category: _selectedCategory ?? _audioCategories.first,
          bytes: bytes,
        ),
      );
    }
    return items;
  }
}

class _ImageGrid extends StatelessWidget {
  final List<IntakeMediaItem> files;
  final ValueChanged<int> onRemove;
  final ValueChanged<int> onReplace;

  const _ImageGrid({
    required this.files,
    required this.onRemove,
    required this.onReplace,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 520 ? 3 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: files.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.78,
          ),
          itemBuilder: (context, index) => _ImageMediaCard(
            item: files[index],
            onRemove: () => onRemove(index),
            onReplace: () => onReplace(index),
          ),
        );
      },
    );
  }
}

class _ImageMediaCard extends StatelessWidget {
  final IntakeMediaItem item;
  final VoidCallback onRemove;
  final VoidCallback onReplace;

  const _ImageMediaCard({
    required this.item,
    required this.onRemove,
    required this.onReplace,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Expanded(
            child: Image.file(
              File(item.path),
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Center(
                child: Icon(Icons.broken_image_outlined, size: 36),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 8, 9, 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.obsidian,
                  ),
                ),
                Text(
                  '${_formatBytes(item.sizeInBytes)} · ${_extension(item.name)}',
                  style: AppTypography.caption.copyWith(fontSize: 10.5),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: onReplace,
                        child: const Text('Replace'),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove image',
                      onPressed: onRemove,
                      icon: const Icon(Icons.delete_outline_rounded),
                      color: AppColors.error,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoMediaCard extends StatefulWidget {
  final IntakeMediaItem item;
  final VoidCallback onRemove;
  final VoidCallback onReplace;

  const _VideoMediaCard({
    required this.item,
    required this.onRemove,
    required this.onReplace,
  });

  @override
  State<_VideoMediaCard> createState() => _VideoMediaCardState();
}

class _VideoMediaCardState extends State<_VideoMediaCard> {
  late final VideoPlayerController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(File(widget.item.path));
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    try {
      await _controller.initialize();
      if (mounted) setState(() {});
    } on PlatformException catch (error) {
      if (mounted) setState(() => _error = error.message ?? error.code);
    } on FileSystemException catch (error) {
      if (mounted) setState(() => _error = error.message);
    }
  }

  Future<void> _togglePlayback() async {
    try {
      if (_controller.value.isPlaying) {
        await _controller.pause();
      } else {
        await _controller.play();
      }
    } on PlatformException catch (error) {
      if (mounted) setState(() => _error = error.message ?? error.code);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initialized = _controller.value.isInitialized;
    return _MediaCardFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: AspectRatio(
              aspectRatio: initialized ? _controller.value.aspectRatio : 16 / 9,
              child: initialized
                  ? ValueListenableBuilder<VideoPlayerValue>(
                      valueListenable: _controller,
                      builder: (context, value, _) => Stack(
                        alignment: Alignment.center,
                        children: [
                          VideoPlayer(_controller),
                          IconButton.filled(
                            onPressed: _togglePlayback,
                            icon: Icon(
                              value.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.white.withValues(
                                alpha: 0.9,
                              ),
                              foregroundColor: AppColors.obsidian,
                            ),
                          ),
                          Positioned(
                            left: 8,
                            right: 8,
                            bottom: 5,
                            child: VideoProgressIndicator(
                              _controller,
                              allowScrubbing: true,
                              colors: const VideoProgressColors(
                                playedColor: AppColors.forestGreen,
                                bufferedColor: AppColors.mintSage,
                                backgroundColor: AppColors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Center(
                      child: _error == null
                          ? const CircularProgressIndicator()
                          : const Icon(Icons.video_file_outlined, size: 36),
                    ),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                'Preview unavailable: $_error',
                style: AppTypography.caption.copyWith(color: AppColors.error),
              ),
            ),
          const SizedBox(height: 9),
          _MediaMetadata(item: widget.item),
          if (_controller.value.isInitialized)
            Text(
              'Duration: ${_formatDuration(_controller.value.duration)}',
              style: AppTypography.caption,
            ),
          Text(
            'Observation: ${widget.item.category}',
            style: AppTypography.caption,
          ),
          _MediaActions(onReplace: widget.onReplace, onRemove: widget.onRemove),
        ],
      ),
    );
  }
}

class _AudioMediaCard extends StatefulWidget {
  final IntakeMediaItem item;
  final VoidCallback onRemove;
  final VoidCallback onReplace;

  const _AudioMediaCard({
    required this.item,
    required this.onRemove,
    required this.onReplace,
  });

  @override
  State<_AudioMediaCard> createState() => _AudioMediaCardState();
}

class _AudioMediaCardState extends State<_AudioMediaCard> {
  late final AudioPlayer _player;
  StreamSubscription<Duration>? _durationSubscription;
  StreamSubscription<PlayerState>? _stateSubscription;
  Duration? _duration;
  PlayerState _state = PlayerState.stopped;
  String? _error;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _durationSubscription = _player.onDurationChanged.listen((duration) {
      if (mounted) setState(() => _duration = duration);
    });
    _stateSubscription = _player.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => _state = state);
    });
    unawaited(_loadAudio());
  }

  Future<void> _loadAudio() async {
    try {
      if (widget.item.path.isNotEmpty) {
        await _player.setSourceDeviceFile(widget.item.path);
      } else if (widget.item.bytes != null) {
        await _player.setSourceBytes(widget.item.bytes!);
      }
      if (mounted) setState(() {});
    } on PlatformException catch (error) {
      if (mounted) setState(() => _error = error.message ?? error.code);
    } on FileSystemException catch (error) {
      if (mounted) setState(() => _error = error.message);
    }
  }

  Future<void> _togglePlayback() async {
    try {
      if (_state == PlayerState.playing) {
        await _player.pause();
      } else {
        await _player.resume();
      }
    } on PlatformException catch (error) {
      if (mounted) setState(() => _error = error.message ?? error.code);
    } on FileSystemException catch (error) {
      if (mounted) setState(() => _error = error.message);
    }
  }

  @override
  void dispose() {
    _durationSubscription?.cancel();
    _stateSubscription?.cancel();
    unawaited(_player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _MediaCardFrame(
      child: Row(
        children: [
          IconButton.filled(
            tooltip: _state == PlayerState.playing
                ? 'Pause audio'
                : 'Play audio',
            onPressed: _error == null ? _togglePlayback : null,
            icon: Icon(
              _state == PlayerState.playing
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
            ),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.mintSage,
              foregroundColor: AppColors.obsidian,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MediaMetadata(item: widget.item),
                Text(
                  'Duration: ${_duration == null ? 'Preparing preview…' : _formatDuration(_duration!)}',
                  style: AppTypography.caption,
                ),
                if (widget.item.category.isNotEmpty)
                  Text(
                    'Observation: ${widget.item.category}',
                    style: AppTypography.caption,
                  ),
                if (_error != null)
                  Text(
                    'Playback unavailable: $_error',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                _MediaActions(
                  onReplace: widget.onReplace,
                  onRemove: widget.onRemove,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MediaCardFrame extends StatelessWidget {
  final Widget child;

  const _MediaCardFrame({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _MediaMetadata extends StatelessWidget {
  final IntakeMediaItem item;

  const _MediaMetadata({required this.item});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.labelLarge,
        ),
        const SizedBox(height: 2),
        Text(
          '${_formatBytes(item.sizeInBytes)} · ${_extension(item.name)}',
          style: AppTypography.caption,
        ),
      ],
    );
  }
}

class _MediaActions extends StatelessWidget {
  final VoidCallback onReplace;
  final VoidCallback onRemove;

  const _MediaActions({required this.onReplace, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 2,
      children: [
        TextButton.icon(
          onPressed: onReplace,
          icon: const Icon(Icons.swap_horiz_rounded, size: 17),
          label: const Text('Replace'),
        ),
        TextButton.icon(
          onPressed: onRemove,
          icon: const Icon(Icons.delete_outline_rounded, size: 17),
          label: const Text('Remove'),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
        ),
      ],
    );
  }
}

class _EmptyMediaState extends StatelessWidget {
  final IntakeMediaKind kind;

  const _EmptyMediaState({required this.kind});

  @override
  Widget build(BuildContext context) {
    final (icon, title, detail) = switch (kind) {
      IntakeMediaKind.image => (
        Icons.photo_outlined,
        'No images selected',
        'Choose one or more photos from your device gallery.',
      ),
      IntakeMediaKind.video => (
        Icons.video_library_outlined,
        'No videos selected',
        'Choose one or more clips from your device gallery.',
      ),
      IntakeMediaKind.audio => (
        Icons.audio_file_outlined,
        'No audio selected',
        'Choose existing recordings from your device files.',
      ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 34, color: AppColors.forestGreen),
          const SizedBox(height: 8),
          Text(title, style: AppTypography.labelLarge),
          const SizedBox(height: 4),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _LocalOnlyNotice extends StatelessWidget {
  final IntakeMediaKind kind;

  const _LocalOnlyNotice({required this.kind});

  @override
  Widget build(BuildContext context) {
    final detail = switch (kind) {
      IntakeMediaKind.image =>
        'Use the gallery picker to select multiple photos. Previews and file details are shown before saving.',
      IntakeMediaKind.video =>
        'Videos are selected from your gallery, with playback controls. The app does not analyse them.',
      IntakeMediaKind.audio =>
        'Choose existing audio from the device file picker. Automatic transcription is not available.',
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.mintSageSoft,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lock_outline_rounded, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$detail Selected files remain on this device. There is no upload or automated interpretation.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.obsidian,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

String _extension(String name) {
  final dot = name.lastIndexOf('.');
  return dot >= 0 && dot < name.length - 1
      ? name.substring(dot + 1).toUpperCase()
      : 'FILE';
}

String _formatDuration(Duration duration) {
  final minutes = duration.inMinutes.toString().padLeft(2, '0');
  final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}
