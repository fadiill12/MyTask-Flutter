import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import '../config/database_helper.dart';
import '../models/tugas_model.dart';
import '../models/user_model.dart';

class DashboardSiswaScreen extends StatefulWidget {
  final User user;

  const DashboardSiswaScreen({super.key, required this.user});

  @override
  State<DashboardSiswaScreen> createState() => _DashboardSiswaScreenState();
}

class _DashboardSiswaScreenState extends State<DashboardSiswaScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  
  String? selectedKelas;
  String? selectedMataPelajaran;
  File? selectedFile;
  bool isUploading = false;
  List<Map<String, dynamic>> myTugasList = [];
  bool isLoadingTugas = true;

  final List<String> kelasList = [
    '10 MIPA 1', '10 MIPA 2', '10 MIPA 3', '10 MIPA 4', '10 MIPA 5', '10 MIPA 6',
    '11 MIPA 1', '11 MIPA 2', '11 MIPA 3', '11 MIPA 4', '11 MIPA 5', '11 MIPA 6',
    '12 MIPA 1', '12 MIPA 2', '12 MIPA 3', '12 MIPA 4', '12 MIPA 5', '12 MIPA 6',
  ];

  final List<String> mataPelajaranList = [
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
    _loadMyTugas();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Dashboard Siswa'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadMyTugas,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildHeaderCard(),
              const SizedBox(height: 24),
              _buildUploadFormCard(),
              const SizedBox(height: 24),
              _buildMyTugasSection(),
              const SizedBox(height: 24),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24.0),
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
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Icon(
              Icons.assignment_turned_in,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Dashboard Siswa',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Upload Tugas Anda',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Selamat datang, ${widget.user.namaLengkap}',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadFormCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Pilih Kelas'),
          const SizedBox(height: 8),
          _buildDropdown(
            value: selectedKelas,
            items: kelasList,
            hint: 'Pilih Kelas',
            onChanged: (value) {
              setState(() {
                selectedKelas = value;
              });
            },
          ),
          
          const SizedBox(height: 20),
          
          _buildSectionTitle('Mata Pelajaran'),
          const SizedBox(height: 8),
          _buildDropdown(
            value: selectedMataPelajaran,
            items: mataPelajaranList,
            hint: 'Pilih Mata Pelajaran',
            onChanged: (value) {
              setState(() {
                selectedMataPelajaran = value;
              });
            },
          ),
          
          const SizedBox(height: 20),
          
          _buildSectionTitle('Upload Tugas'),
          const SizedBox(height: 12),
          _buildFileUploadSection(),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.blue[600],
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required String hint,
    required void Function(String?) onChanged,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(
            hint,
            style: TextStyle(color: Colors.grey[600]),
          ),
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down, color: Colors.blue[600]),
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildFileUploadSection() {
    return Column(
      children: [
        InkWell(
          onTap: _pickPdfFile,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.blue[300]!,
                style: BorderStyle.solid,
                width: 2,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.picture_as_pdf,
                  size: 48,
                  color: Colors.blue[600],
                ),
                const SizedBox(height: 12),
                Text(
                  'Pilih PDF',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap untuk memilih file PDF',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
        
        if (selectedFile != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green[300]!),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green[600], size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    selectedFile!.path.split('/').last,
                    style: TextStyle(
                      color: Colors.green[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: Colors.red[600], size: 20),
                  onPressed: () {
                    setState(() {
                      selectedFile = null;
                    });
                  },
                ),
              ],
            ),
          ),
        ],
        
        if (selectedFile == null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Belum ada file yang dipilih',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMyTugasSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Tugas Saya'),
          const SizedBox(height: 16),
          
          if (isLoadingTugas)
            Center(
              child: CircularProgressIndicator(color: Colors.blue[600]),
            )
          else if (myTugasList.isEmpty)
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.assignment_outlined,
                    size: 48,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada tugas yang dikumpulkan',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            )
          else
            Column(
              children: myTugasList.map((tugas) => _buildMyTugasCard(tugas)).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildMyTugasCard(Map<String, dynamic> tugas) {
    final statusColor = _getStatusColor(tugas['status']);
    final statusIcon = _getStatusIcon(tugas['status']);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12.0),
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
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 16),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tugas['mata_pelajaran'] ?? 'Unknown',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        tugas['kelas'] ?? 'Unknown',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(8),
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
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.picture_as_pdf, size: 14, color: Colors.blue[600]),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        tugas['file_name'] ?? 'Unknown',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                Row(
                  children: [
                    Icon(Icons.schedule, size: 14, color: Colors.blue[600]),
                    const SizedBox(width: 6),
                    Text(
                      _formatDate(tugas['submitted_at']),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                
                if (tugas['feedback'] != null && tugas['feedback'].toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Feedback:',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue[700],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tugas['feedback'],
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.blue[800],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _canSubmit() ? _submitTugas : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[600],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              elevation: _canSubmit() ? 4 : 0,
            ),
            child: isUploading
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text('Mengupload...', style: TextStyle(fontSize: 16)),
                    ],
                  )
                : Text(
                    'SUBMIT TUGAS',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton(
            onPressed: _logout,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red[600],
              side: BorderSide(color: Colors.red[600]!, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: Text(
              'LOGOUT',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _loadMyTugas() async {
    setState(() {
      isLoadingTugas = true;
    });

    try {
      final data = await _databaseHelper.getTugasByUserId(widget.user.id!);
      setState(() {
        myTugasList = data.map((tugas) => tugas.toMap()).toList();
        isLoadingTugas = false;
      });
    } catch (e) {
      setState(() {
        isLoadingTugas = false;
      });
      _showSnackBar('Gagal memuat tugas: $e', isError: true);
    }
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

  bool _canSubmit() {
    return selectedKelas != null && 
           selectedMataPelajaran != null && 
           selectedFile != null && 
           !isUploading;
  }

  Future<void> _pickPdfFile() async {
    try {
      if (await Permission.storage.request().isGranted ||
          await Permission.manageExternalStorage.request().isGranted) {
        
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf'],
          allowMultiple: false,
        );

        if (result != null && result.files.isNotEmpty) {
          setState(() {
            selectedFile = File(result.files.first.path!);
          });
        }
      } else {
        _showSnackBar('Izin akses storage diperlukan untuk memilih file', isError: true);
      }
    } catch (e) {
      _showSnackBar('Gagal memilih file: $e', isError: true);
    }
  }

  Future<void> _submitTugas() async {
    if (!_canSubmit()) return;

    setState(() {
      isUploading = true;
    });

    try {
      final appDir = await getApplicationDocumentsDirectory();
      final kelasDir = Directory('${appDir.path}/$selectedKelas');
      final mataPelajaranDir = Directory('${kelasDir.path}/$selectedMataPelajaran');
      
      if (!await kelasDir.exists()) {
        await kelasDir.create(recursive: true);
      }
      if (!await mataPelajaranDir.exists()) {
        await mataPelajaranDir.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final originalFileName = selectedFile!.path.split('/').last;
      final fileName = '${timestamp}_$originalFileName';
      final destinationPath = '${mataPelajaranDir.path}/$fileName';

      await selectedFile!.copy(destinationPath);

      final tugas = Tugas(
        userId: widget.user.id!,
        kelas: selectedKelas!,
        mataPelajaran: selectedMataPelajaran!,
        filePath: destinationPath,
        fileName: fileName,
        submittedAt: DateTime.now().toIso8601String(),
      );

      await _databaseHelper.insertTugas(tugas);

      setState(() {
        selectedKelas = null;
        selectedMataPelajaran = null;
        selectedFile = null;
        isUploading = false;
      });

      _loadMyTugas();

      _showSnackBar('Tugas berhasil diupload!');

    } catch (e) {
      setState(() {
        isUploading = false;
      });
      _showSnackBar('Gagal mengupload tugas: $e', isError: true);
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
                Navigator.of(context).pushReplacementNamed('/login');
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