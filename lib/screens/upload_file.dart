import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart'; // Import the file_picker package
import 'package:http/http.dart' as http; // Uncommented for API upload
import 'dart:convert'; // Uncommented for API upload
import 'package:flutter_secure_storage/flutter_secure_storage.dart'; // Uncommented for API upload
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';


class UploadFilePage extends StatefulWidget {
  final String? Story_Id; // To receive assignment ID
  final String? assignmentTitle; // To receive assignment title
  final String? assignmentDescription; // New: To receive assignment description

  const UploadFilePage({
    super.key,
    this.Story_Id,
    this.assignmentTitle,
    this.assignmentDescription, // New: Make optional
  });

  @override
  State<UploadFilePage> createState() => _UploadFilePageState();
}

class _UploadFilePageState extends State<UploadFilePage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _scriptController = TextEditingController();
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
  List<PlatformFile> _selectedFiles = [];

  @override
  void initState() {
    super.initState();
    if (widget.assignmentTitle != null) {
      _titleController.text = widget.assignmentTitle!;
    }
  }


  bool _isPickingFiles = false;
  bool _isUploading = false;
  double _uploadProgress = 0.0;

  Future<void> _pickFile() async {
    setState(() {
      _isPickingFiles = true;
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        withReadStream: true,
        withData: false,
      );

      if (result == null || result.files.isEmpty) {
        // ✅ Load default image from assets
        final byteData = await rootBundle.load('lib/images/tv.jpg');
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/tv.jpg');
        await file.writeAsBytes(byteData.buffer.asUint8List());

        setState(() {
          _selectedFiles.add(PlatformFile(
            name: 'tv.jpg',
            path: file.path,
            size: file.lengthSync(),
            bytes: byteData.buffer.asUint8List(),
          ));
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No file selected')),
        );
      } else {
        setState(() {
          _selectedFiles.addAll(result.files);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking files: $e')),
      );
    } finally {
      setState(() {
        _isPickingFiles = false;
      });
    }
  }

  Future<void> _uploadFile() async {
    try {
      final String? jwtToken = await secureStorage.read(key: 'token');
      final String? userCode = await secureStorage.read(key: 'userCode');

      final String title = _titleController.text.trim();
      final String script = _scriptController.text.trim();

      if (title.isEmpty || script.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Title and Script can`t be empty'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 1),
          ),
        );
        return;
      }


      setState(() {
        _isUploading = true;
        _uploadProgress = 0.0;
      });

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('https://bvnwis.tv9.com/api/reporter/assignmentupload'),
      );

      if (jwtToken != null) {
        request.headers['Authorization'] = 'Bearer $jwtToken';
      }

      request.fields['title'] = _titleController.text;
      request.fields['description'] = _descriptionController.text;
      request.fields['script'] = _scriptController.text;
      request.fields['userId'] = userCode ?? '';
      request.fields['Story_Id']= widget.Story_Id ?? '';

      // 🟢 If no files selected, attach the default image
      List<PlatformFile> filesToUpload = _selectedFiles;
      if (filesToUpload.isEmpty) {
        final byteData = await rootBundle.load('lib/images/tv.jpg');
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/tv.jpg');
        await file.writeAsBytes(byteData.buffer.asUint8List());
        final defaultFile = PlatformFile(
          name: 'tv.jpg',
          path: file.path,
          size: file.lengthSync(),
          bytes: byteData.buffer.asUint8List(),
        );
        filesToUpload = [defaultFile];
      }

      int totalByteLength = 0;
      for (var file in filesToUpload) {
        totalByteLength += file.size;
        request.files.add(await http.MultipartFile.fromPath('files[]', file.path!));
      }

      final streamedResponse = await request.send();

      // Track upload progress
      int bytesSent = 0;
      final List<int> responseBytes = [];

      streamedResponse.stream.listen(
            (chunk) {
          responseBytes.addAll(chunk); // collect bytes
          bytesSent += chunk.length;
          setState(() {
            _uploadProgress = totalByteLength == 0 ? 0 : bytesSent / totalByteLength;
          });
        },
        onDone: () async {
          setState(() {
            _isUploading = false;
          });

          final body = utf8.decode(responseBytes); // decode from collected bytes

          if (streamedResponse.statusCode == 200) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Upload successful!')),
            );
            Navigator.pop(context);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Upload failed: ${streamedResponse.statusCode} - $body')),
            );
          }
        },
        onError: (e) {
          setState(() {
            _isUploading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Upload failed: $e')),
          );
        },
        cancelOnError: true,
      );

    } catch (e) {
      setState(() {
        _isUploading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload error: $e')),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Document'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context); // Regular pop, no special result needed here
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              // Handle user profile action
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(screenWidth * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Displaying Assignment Title if available
            if (widget.assignmentTitle != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Text(
                  'Assignment: ${widget.assignmentTitle!}',
                  style: TextStyle(
                    fontSize: screenWidth * 0.045,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey[700],
                  ),
                ),
              ),

            // Title field
            Text.rich(
              TextSpan(
                text: 'Title ',
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                children: [
                  TextSpan(
                    text: '*',
                    style: TextStyle(
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: screenHeight * 0.01),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  vertical: screenHeight * 0.02,
                  horizontal: screenWidth * 0.03,
                ),
              ),
              maxLines: null,
              keyboardType: TextInputType.multiline,
              style: TextStyle(fontSize: screenWidth * 0.04),
            ),
            SizedBox(height: screenHeight * 0.03),

            // Description field (Optional)
            Text(
              'Description',
              style: TextStyle(
                fontSize: screenWidth * 0.04,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  vertical: screenHeight * 0.02,
                  horizontal: screenWidth * 0.03,
                ),
              ),
              maxLines: null,
              keyboardType: TextInputType.multiline,
              style: TextStyle(fontSize: screenWidth * 0.04),
            ),
            SizedBox(height: screenHeight * 0.03),

            // Script field
            Text.rich(
              TextSpan(
                text: 'Script ',
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                children: [
                  TextSpan(
                    text: '*',
                    style: TextStyle(
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: screenHeight * 0.01),
            TextField(
              controller: _scriptController,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  vertical: screenHeight * 0.02,
                  horizontal: screenWidth * 0.03,
                ),
              ),
              maxLines: null,
              keyboardType: TextInputType.multiline,
              style: TextStyle(fontSize: screenWidth * 0.04),
            ),
            SizedBox(height: screenHeight * 0.04),

            if (_isPickingFiles)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10.0),
                child: LinearProgressIndicator(),
              ),

            if (_isUploading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: Column(
                  children: [
                    const Text(
                      'Uploading...',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    LinearProgressIndicator(
                      value: (_uploadProgress.isFinite && _uploadProgress >= 0 && _uploadProgress <= 1)
                          ? _uploadProgress
                          : null, // fallback to indeterminate
                    ),
                    Text(
                      (_uploadProgress.isFinite)
                          ? '${(_uploadProgress * 100).toStringAsFixed(0)}%'
                          : '0%',
                    ),

                  ],
                ),
              ),

            // Upload File Section
            Text(
              'Upload File',
              style: TextStyle(
                fontSize: screenWidth * 0.04,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            GestureDetector(
              onTap: _pickFile,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(color: Colors.grey[400]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(Icons.add, size: screenWidth * 0.1, color: Colors.grey[600]),
                    Text(
                      'Browse or Take Photo',
                      style: TextStyle(fontSize: screenWidth * 0.04, color: Colors.grey[600]),
                    ),

                    if (_selectedFiles.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Container(
                          constraints: BoxConstraints(
                            maxHeight: screenHeight * 0.4,
                          ),
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: _selectedFiles.length,
                            itemBuilder: (context, index) {
                              final file = _selectedFiles[index];
                              final isImage = ['jpg', 'jpeg', 'png'].contains(file.extension?.toLowerCase());
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (isImage && file.bytes != null)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.memory(
                                          file.bytes!,
                                          width: screenWidth * 0.2,
                                          height: screenWidth * 0.2,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    else
                                      const Icon(Icons.insert_drive_file, size: 40, color: Colors.grey),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        file.name,
                                        style: const TextStyle(fontSize: 13),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      )
                  ],
                ),
              ),
            ),

            SizedBox(height: screenHeight * 0.01),
            Text('(Supported: MP4, JPG, PDF)', style: TextStyle(fontSize: screenWidth * 0.035, color: Colors.grey[600])),
            SizedBox(height: screenHeight * 0.04),

            // Submit & Upload Button
            SizedBox(
              width: double.infinity,
              height: screenHeight * 0.07,
              child: ElevatedButton.icon(
                onPressed: _uploadFile,
                icon: const Icon(Icons.cloud_upload, color: Colors.white),
                label: Text(
                  'Submit',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: screenWidth * 0.045,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
