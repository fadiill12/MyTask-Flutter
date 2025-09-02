class Tugas {
  final int? id;
  final int userId;
  final String kelas;
  final String mataPelajaran;
  final String filePath;
  final String fileName;
  final String submittedAt;
  final String status; 
  final String? feedback;

  Tugas({
    this.id,
    required this.userId,
    required this.kelas,
    required this.mataPelajaran,
    required this.filePath,
    required this.fileName,
    required this.submittedAt,
    this.status = 'pending',
    this.feedback,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'kelas': kelas,
      'mata_pelajaran': mataPelajaran,
      'file_path': filePath,
      'file_name': fileName,
      'submitted_at': submittedAt,
      'status': status,
      'feedback': feedback,
    };
  }

  factory Tugas.fromMap(Map<String, dynamic> map) {
    return Tugas(
      id: map['id'],
      userId: map['user_id'],
      kelas: map['kelas'],
      mataPelajaran: map['mata_pelajaran'],
      filePath: map['file_path'],
      fileName: map['file_name'],
      submittedAt: map['submitted_at'],
      status: map['status'] ?? 'pending',
      feedback: map['feedback'],
    );
  }

  Tugas copyWith({
    int? id,
    int? userId,
    String? kelas,
    String? mataPelajaran,
    String? filePath,
    String? fileName,
    String? submittedAt,
    String? status,
    String? feedback,
  }) {
    return Tugas(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      kelas: kelas ?? this.kelas,
      mataPelajaran: mataPelajaran ?? this.mataPelajaran,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      submittedAt: submittedAt ?? this.submittedAt,
      status: status ?? this.status,
      feedback: feedback ?? this.feedback,
    );
  }
}