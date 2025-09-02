import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_file/open_file.dart';
import 'dart:io';
import '../config/database_helper.dart';
import '../models/user_model.dart';

class DashboardGuruScreen extends StatefulWidget {
  final User user;

  const DashboardGuruScreen({super.key, required this.user});

  @override
  State<DashboardGuruScreen> createState() => _DashboardGuruScreenState();
}

class _DashboardGuruScreenState extends State<DashboardGuruScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  
  String? selectedKelas;
  String? selectedMataPelajaran;
  String searchQuery = '';
  List<Map<String, dynamic>> tugasList = [];
  List<Map<String, dynamic>> filteredTugasList = [];
  bool isLoading = true;
  bool isDownloading = false;
  String? downloadingId;

  final List<String> kelasList = [
    'Semua Kelas',
    '10 MIPA 1', '10 MIPA 2', '10 MIPA 3', '10 MIPA 4', '10 MIPA 5', '10 MIPA 6',
    '11 MIPA 1', '11 MIPA 2', '11 MIPA 3', '11 MIPA 4', '11 MIPA 5', '11 MIPA 6',
    '12 MIPA 1', '12 MIPA 2', '12 MIPA 3', '12 MIPA 4', '12 MIPA 5', '12 MIPA 6',
  ];

  final List<String> mataPelajaranList = [
    'Semua Mata Pelajaran',
    'Matematika',
    'Fisika', 
    'Kimia',
    'Biologi',
    'Bahasa Indonesia',
    'Bahasa Inggris',
    'Sejarah',
    'Geografi',
    'Ekonomi',
    'Sosiologi',
    'PKN',
    'Agama',
  ];

  @override
  void initState() {
    super.initState();
    selectedKelas = 'Semua Kelas';
    selectedMataPelajaran = 'Semua Mata Pelajaran';
    _loadTugasData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Dashboard Guru'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadTugasData,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeaderCard(),
            _buildFilterSection(),
            Expanded(
              child: isLoading
                  ? _buildLoadingWidget()
                  : filteredTugasList.isEmpty
                      ? _buildEmptyWidget()
                      : _buildTugasListView(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _logout,
        backgroundColor: Colors.red[600],
        child: Icon(Icons.logout, color: Colors.white),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[600]!, Colors.blue[400]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Icon(
              Icons.assignment_turned_in,
              size: 32,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Dashboard Guru',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Kelola Tugas Siswa',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Selamat datang, ${widget.user.namaLengkap}',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kelas',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    _buildDropdown(
                      value: selectedKelas,
                      items: kelasList,
                      onChanged: (value) {
                        setState(() {
                          selectedKelas = value;
                        });
                        _filterTugas();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mata Pelajaran',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    _buildDropdown(
                      value: selectedMataPelajaran,
                      items: mataPelajaranList,
                      onChanged: (value) {
                        setState(() {
                          selectedMataPelajaran = value;
                        });
                        _filterTugas();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Text(
            'Cari Tugas',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.blue[600],
            ),
          ),
          const SizedBox(height: 4),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase();
                });
                _filterTugas();
              },
              decoration: InputDecoration(
                hintText: 'Cari berdasarkan nama siswa atau file...',
                hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
                prefixIcon: Icon(Icons.search, color: Colors.blue[600], size: 20),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down, color: Colors.blue[600], size: 20),
          style: TextStyle(color: Colors.black87, fontSize: 14),
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item, style: TextStyle(fontSize: 14)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildLoadingWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.blue[600]),
          const SizedBox(height: 16),
          Text(
            'Memuat data tugas...',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Tidak ada tugas ditemukan',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Belum ada siswa yang mengumpulkan tugas\natau sesuaikan filter pencarian',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTugasListView() {
    return Container(
      margin: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Text(
              'Ditemukan ${filteredTugasList.length} tugas',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              itemCount: filteredTugasList.length,
              itemBuilder: (context, index) {
                final tugas = filteredTugasList[index];
                return _buildTugasCard(tugas);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTugasCard(Map<String, dynamic> tugas) {
    final isCurrentlyDownloading = downloadingId == tugas['id'].toString();
    final statusColor = _getStatusColor(tugas['status']);
    final statusIcon = _getStatusIcon(tugas['status']);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tugas['nama_lengkap'] ?? 'Unknown',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        'NIS: ${tugas['nis_nip'] ?? 'Unknown'}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getStatusText(tugas['status']),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoRow(
                        Icons.class_,
                        'Kelas',
                        tugas['kelas'] ?? 'Unknown',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildInfoRow(
                        Icons.book,
                        'Mata Pelajaran',
                        tugas['mata_pelajaran'] ?? 'Unknown',
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                _buildInfoRow(
                  Icons.picture_as_pdf,
                  'File',
                  tugas['file_name'] ?? 'Unknown',
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  Icons.schedule,
                  'Dikumpulkan',
                  _formatDate(tugas['submitted_at']),
                ),
                
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: isCurrentlyDownloading 
                            ? null 
                            : () => _downloadFile(tugas),
                        icon: isCurrentlyDownloading
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : Icon(Icons.download, size: 18),
                        label: Text(
                          isCurrentlyDownloading ? 'Downloading...' : 'Download',
                          style: TextStyle(fontSize: 14),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[600],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showStatusUpdateDialog(tugas),
                        icon: Icon(Icons.edit, size: 18),
                        label: Text('Update Status', style: TextStyle(fontSize: 14)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.blue[600],
                          side: BorderSide(color: Colors.blue[600]!),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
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

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.blue[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _loadTugasData() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data = await _databaseHelper.getTugasWithUserInfo();
      setState(() {
        tugasList = data;
        isLoading = false;
      });
      _filterTugas();
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showSnackBar('Gagal memuat data: $e', isError: true);
    }
  }

  void _filterTugas() {
    List<Map<String, dynamic>> filtered = tugasList;

    if (selectedKelas != null && selectedKelas != 'Semua Kelas') {
      filtered = filtered.where((tugas) => tugas['kelas'] == selectedKelas).toList();
    }

    if (selectedMataPelajaran != null && selectedMataPelajaran != 'Semua Mata Pelajaran') {
      filtered = filtered.where((tugas) => tugas['mata_pelajaran'] == selectedMataPelajaran).toList();
    }

    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((tugas) {
        final namaLengkap = (tugas['nama_lengkap'] ?? '').toString().toLowerCase();
        final fileName = (tugas['file_name'] ?? '').toString().toLowerCase();
        return namaLengkap.contains(searchQuery) || fileName.contains(searchQuery);
      }).toList();
    }

    setState(() {
      filteredTugasList = filtered;
    });
  }

  Future<void> _downloadFile(Map<String, dynamic> tugas) async {
    setState(() {
      isDownloading = true;
      downloadingId = tugas['id'].toString();
    });

    try {
      if (await Permission.storage.request().isGranted ||
          await Permission.manageExternalStorage.request().isGranted) {
        
        final sourceFile = File(tugas['file_path']);
        
        if (await sourceFile.exists()) {
          final downloadsDir = await getExternalStorageDirectory();
          final downloadPath = '${downloadsDir!.path}/Downloads';
          final downloadDir = Directory(downloadPath);
          
          if (!await downloadDir.exists()) {
            await downloadDir.create(recursive: true);
          }

          final fileName = tugas['file_name'];
          final destinationPath = '$downloadPath/$fileName';
          
          await sourceFile.copy(destinationPath);
          
          _showSnackBar('File berhasil didownload ke Downloads');
          
          _showOpenFileDialog(destinationPath);
          
        } else {
          _showSnackBar('File tidak ditemukan', isError: true);
        }
      } else {
        _showSnackBar('Izin akses storage diperlukan', isError: true);
      }
    } catch (e) {
      _showSnackBar('Gagal mendownload file: $e', isError: true);
    } finally {
      setState(() {
        isDownloading = false;
        downloadingId = null;
      });
    }
  }

  void _showOpenFileDialog(String filePath) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Download Selesai'),
          content: Text('File telah didownload. Apakah ingin membuka file sekarang?'),
          actions: [
            TextButton(
              child: Text('Nanti'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text('Buka File'),
              onPressed: () {
                Navigator.of(context).pop();
                OpenFile.open(filePath);
              },
            ),
          ],
        );
      },
    );
  }

  void _showStatusUpdateDialog(Map<String, dynamic> tugas) {
    String selectedStatus = tugas['status'];
    String feedback = tugas['feedback'] ?? '';
    final feedbackController = TextEditingController(text: feedback);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Update Status Tugas'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Siswa: ${tugas['nama_lengkap']}'),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedStatus,
                    decoration: InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(value: 'pending', child: Text('Pending')),
                      DropdownMenuItem(value: 'approved', child: Text('Disetujui')),
                      DropdownMenuItem(value: 'rejected', child: Text('Ditolak')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedStatus = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: feedbackController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Feedback (Opsional)',
                      border: OutlineInputBorder(),
                      hintText: 'Berikan feedback untuk siswa...',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  child: Text('Batal'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                ElevatedButton(
                  child: Text('Update'),
                  onPressed: () async {
                    try {
                      await _databaseHelper.updateTugasStatus(
                        tugas['id'],
                        selectedStatus,
                        feedbackController.text.trim().isEmpty ? null : feedbackController.text.trim(),
                      );
                      Navigator.of(context).pop();
                      _loadTugasData();
                      _showSnackBar('Status tugas berhasil diupdate');
                    } catch (e) {
                      _showSnackBar('Gagal update status: $e', isError: true);
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'approved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.pending;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'approved':
        return 'Disetujui';
      case 'rejected':
        return 'Ditolak';
      default:
        return 'Pending';
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'Unknown';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }

 void _logout() {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('Konfirmasi Logout'),
        content: Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            child: Text('Batal'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: Text('Logout', style: TextStyle(color: Colors.red)),
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/welcome', 
                (route) => false,
              );
            },
          ),
        ],
      );
    },
  );
}

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red[600] : Colors.green[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}