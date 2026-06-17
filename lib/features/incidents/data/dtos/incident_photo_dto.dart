// MBGTrack — IncidentPhoto DTO.

import 'package:equatable/equatable.dart';

class IncidentPhotoDto extends Equatable {
  const IncidentPhotoDto({
    required this.id,
    required this.storagePath,
    required this.uploadedAt,
    this.previewUrl,
    this.width,
    this.height,
    this.caption,
  });

  final String id;
  final String storagePath;

  /// Epoch milliseconds.
  final int uploadedAt;

  final String? previewUrl;
  final int? width;
  final int? height;
  final String? caption;

  factory IncidentPhotoDto.fromJson(Map<String, dynamic> json) {
    return IncidentPhotoDto(
      id: json['id'] as String,
      storagePath: json['storagePath'] as String? ?? '',
      uploadedAt: (json['uploadedAt'] as num?)?.toInt() ?? 0,
      previewUrl: json['previewUrl'] as String?,
      width: (json['width'] as num?)?.toInt(),
      height: (json['height'] as num?)?.toInt(),
      caption: json['caption'] as String?,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'storagePath': storagePath,
        'uploadedAt': uploadedAt,
        if (previewUrl != null) 'previewUrl': previewUrl,
        if (width != null) 'width': width,
        if (height != null) 'height': height,
        if (caption != null) 'caption': caption,
      };

  @override
  List<Object?> get props => <Object?>[
        id,
        storagePath,
        uploadedAt,
        previewUrl,
        width,
        height,
        caption,
      ];
}
