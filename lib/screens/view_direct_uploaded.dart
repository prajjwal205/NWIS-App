import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart'; //  used for For date formatting

class ViewDirectUploadedPage extends StatefulWidget { // Renamed class
  const ViewDirectUploadedPage({super.key});

  @override
  State<ViewDirectUploadedPage> createState() => _ViewDirectUploadedPageState(); // Renamed state class
}

class _ViewDirectUploadedPageState extends State<ViewDirectUploadedPage> { // Renamed state class
  DateTime? _startDate;
  DateTime? _endDate;
  final TextEditingController _searchController = TextEditingController();
  final _storage = const FlutterSecureStorage();
  List<Map<String, String>> _documents = [];
  bool _isLoading = true; // Set to true initially to show loading spinner
  String? _errorMessage;
  // Dummy data for demonstration
  // MODIFIED: Uncommented initState to call _fetchDocuments
  @override
  void initState() {
    super.initState();
    _fetchDocuments(); // Fetch documents when the page initializes
  }

  // MODIFIED: Uncommented and activated _fetchDocuments to fetch from API
  Future<void> _fetchDocuments() async {
    setState(() {
      _isLoading = true; // Set loading to true
      _errorMessage = null; // Clear any previous errors
      _documents = []; // Clear old data
    });

    try {
      // Retrieve JWT token from secure storage
      final String? jwtToken = await _storage.read(key: 'token');
      final String? userCode = await _storage.read(key: 'userCode'); // Get the userCode (assuming stored during login)

      // if (jwtToken == null || jwtToken.isEmpty || userCode == null || userCode.isEmpty) {
      //   setState(() {
      //     _errorMessage = 'User code or token not found. Please log in again';
      //     _isLoading = false;
      //   });
      //   return;
      // }

      // IMPORTANT: Replace with your actual API URL for fetching documents
      // Include userCode as a query parameter or in the path as your API expects
      final Uri documentsApiUrl = Uri.parse('https://bvnwis.tv9.com/api/reporter/getdirectupload?userCode=$userCode');

      final http.Response response = await http.get(
        documentsApiUrl,
        headers: <String, String>{
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwtToken', // Optional if your API requires it
        },
      );


      if (response.statusCode == 200) {
        final List<dynamic> responseList = jsonDecode(response.body);
        List<Map<String, String>> fetchedDocs = [];

        // int i=1;
        for (var item in responseList) {
          fetchedDocs.add({
            // 'sn': i.toString(),
            'script': item['File_Script'] ?? '',
            // 'status': item['Status'] ?? '',
            'title': item['Title'] ?? '',
            'description': item['File_Description'] ?? '',
            'uploaded_date': item['Upload_Date'] ?? '',
          });
          // i++;

        }


        fetchedDocs.sort((a, b) {
          final format = DateFormat('dd-MM-yy  HH:mm');
          try {
            final dateA = format.parse(a['uploaded_date'] ?? '', true);
            final dateB = format.parse(b['uploaded_date'] ?? '', true);
            return dateB.compareTo(dateA); // Descending order
          } catch (e) {
            return 0; // If parsing fails, keep original order
          }
        });

        for (var i=0;i<responseList.length;i++) {
          fetchedDocs[i]['sn'] = (i + 1).toString();
        }

        setState(() {
          _documents = fetchedDocs; // Update the list with fetched data
          _isLoading = false; // Hide loading spinner
        });
      } else {
        _errorMessage = 'Failed to load documents. Status: ${response.statusCode}';
        try {
          final Map<String, dynamic> errorData = jsonDecode(response.body);
          _errorMessage = errorData['message'] ?? _errorMessage;
        } catch (e) { /* not JSON, or no 'message' field */ }
        setState(() {_isLoading = false;});
      }
    } catch (e) {
      _errorMessage = 'Network error: Could not connect to document server. $e';
      setState(() {_isLoading = false;});
    }
  }



  List<Map<String, String>> get _filteredDocuments {
    List<Map<String, String>> filtered = _documents;
    // Add more dummy data as needed


    // Filter by date range
    final dateFormat = DateFormat('dd-MM-yy  HH:mm');

    if (_startDate != null && _endDate != null) {
      filtered = filtered.where((doc) {
        if (doc['uploaded_date'] == null || doc['uploaded_date']!.isEmpty) return false;

        try {
          DateTime docDate = dateFormat.parse(doc['uploaded_date']!);
          return docDate.isAfter(_startDate!.subtract(const Duration(days: 0))) &&
              docDate.isBefore(_endDate!.add(const Duration(days: 1)));
        } catch (e) {
          print('Date parse error: $e');
          return false;
        }
      }).toList();
    }

    // Filter by search query (case-insensitive on title and description)
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      filtered = filtered.where((doc) {
        return (doc['title']?.toLowerCase().contains(query) ?? false) ||
            (doc['description']?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    return filtered;
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );
    if (picked != null && (picked.start != _startDate || picked.end != _endDate)) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  void _showFullScript(String script) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Full Script'),
          content: SingleChildScrollView(
            child: Text(script),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Direct Uploaded Documents'), // Changed title
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context, true); // Pop with true to open drawer
          },
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Date Range',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: screenWidth * 0.01),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _selectDateRange(context),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            vertical: screenWidth * 0.03,
                            horizontal: screenWidth * 0.03,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(5.0),
                          ),
                          child: Text(
                            _startDate == null || _endDate == null
                                ? 'Select Date Range'
                                : '${DateFormat('dd/MM/yyyy').format(_startDate!)} - ${DateFormat('dd/MM/yyyy').format(_endDate!)}',
                            style: TextStyle(fontSize: screenWidth * 0.04),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.02),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search...',
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.search), // Search icon
                            onPressed: () {
                              setState(() {
                                // Trigger rebuild to apply search filter
                              });
                            },
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            vertical: screenWidth * 0.03,
                            horizontal: screenWidth * 0.03,
                          ),
                        ),
                        onSubmitted: (value) {
                          setState(() {
                            // Trigger rebuild to apply search filter on submit
                          });
                        },
                        style: TextStyle(fontSize: screenWidth * 0.04),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenWidth * 0.02),
                Text(
                  'Show ${_filteredDocuments.length} entries',
                  style: TextStyle(fontSize: screenWidth * 0.035, color: Colors.grey[700]),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: screenWidth * 0.05, // Responsive column spacing
                  dataRowMinHeight: screenWidth * 0.12,
                  dataRowMaxHeight: screenWidth * 0.15,

                  border: TableBorder.all(color: Colors.black),
                  columns: const [
                    DataColumn(label: Text('S.No.', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Script', style: TextStyle(fontWeight: FontWeight.bold))),
                    // DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Title', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Description', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Uploaded Date', style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: _filteredDocuments.map((doc) {
                    return DataRow(cells: [
                      DataCell( Text(doc['sn']??'')),
                      DataCell(
                        GestureDetector(
                          onTap: () => _showFullScript(doc['script']!),
                          child: const Icon(Icons.description, color: Colors.blue), // Script icon
                        ),
                      ),
                      // DataCell(Text(doc['status']!)),
                      DataCell(SizedBox(
                        width: 350, // Adjust width as needed
                        child: Text(
                          doc['title'] ?? '',
                          maxLines: 3, // Allow up to 3 lines
                          overflow: TextOverflow.ellipsis, // Adds "..." at the end if too long
                          softWrap: true,
                          style: const TextStyle(fontSize: 14), // Optional styling
                        ),
                      ),),
                      DataCell(SizedBox(
                        width: 350, // Adjust width as needed
                        child: Text(
                          doc['description'] ?? '',
                          maxLines: 3, // Allow up to 3 lines
                          overflow: TextOverflow.ellipsis, // Adds "..." at the end if too long
                          softWrap: true,
                          style: const TextStyle(fontSize: 14), // Optional styling
                        ),
                      ),),
                      DataCell(Text(doc['uploaded_date']!)),
                    ]);
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
