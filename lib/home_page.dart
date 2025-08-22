import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart'; // Import flutter_svg
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:tvapp/screens/upload_file.dart';
import 'package:tvapp/widget/app_drawer.dart';
import 'package:flutter/services.dart';



class HomePage extends StatefulWidget {
  final String jwtToken;
  final String userName;
  final String userCode;
  final String userRole;


  const HomePage({super.key,
    required this.jwtToken,
    required this.userCode,
    required this.userName, required this.userRole,
  }); //req

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  // added homepage
  DateTime? _startDate;
  DateTime? _endDate;
  final TextEditingController _searchController = TextEditingController();
  final _storage = const FlutterSecureStorage(); // Initialize secure storage

  // MODIFIED: Removed all dummy data. This list will now be populated by the API.
  List<Map<String, String>> _documents = [];

  bool _isLoading = true; // Set to true initially to show loading spinner
  String? _errorMessage;
  @override
  void initState() {
    super.initState();

    // 🔒 Lock to portrait only when this page is opened
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);



    _startDate = DateTime.now();
    _endDate = DateTime.now();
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


      final String date = DateFormat('dd-MM-yy  HH:mm').format(DateTime.now());


      if (jwtToken == null || jwtToken.isEmpty || userCode == null || userCode.isEmpty) {
        setState(() {
          _errorMessage = 'User code or token not found. Please log in again';
          _isLoading = false;
        });
        return;
      }



      // IMPORTANT: Replace with your actual API URL for fetching documents
      // Include userCode as a query parameter or in the path as your API expects
      final Uri documentsApiUrl = Uri.parse('https://bvnwis.tv9.com/api/GetAssignments?usercode=$userCode');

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


        for (var item in responseList) {
          String userCode = item['Assigned_By'] ?? '';
          String assignedByName = '';

          // Fetch user name using userId
          if (userCode.isNotEmpty) {
            final userResponse = await http.get(
              Uri.parse('https://bvnwis.tv9.com/api/User/Id?userCode=$userCode'), // Replace with your actual API
              headers: {
                'Authorization': 'Bearer $jwtToken', // If needed
                'Content-Type': 'application/json',
              },
            );

            if (userResponse.statusCode == 200) {
              final userData = json.decode(userResponse.body);
              assignedByName = userData['U_Name'] ?? 'Unknown';
            } else {
              print('Failed to fetch user name for ID: $userCode');
            }
          }

          fetchedDocs.add({
            'storyId': item['Strory_Id'] ?? 'nothing',
            'title': item['Story_Name'] ?? '',
            'category': item['Story_Category'] ?? '',
            'shootType': item['Shoot_Type'] ?? '',
            'assignedBy': assignedByName,
            'shootDate': item['ShootDate'] ?? '',
            'createdDate': item['Created_at'] ?? '',
          });
        }

        fetchedDocs.sort((a, b) {
          final format = DateFormat('dd-MM-yy  HH:mm');
          try {
            final dateA = format.parse(a['createdDate'] ?? '', true);
            final dateB = format.parse(b['createdDate'] ?? '', true);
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

    // Filter by date range
    final dateFormat = DateFormat('dd-MM-yy  HH:mm');

    if (_startDate != null && _endDate != null) {
      filtered = filtered.where((doc) {
        if (doc['shootDate'] == null || doc['shootDate']!.isEmpty) return false;

        try {
          DateTime docDate = dateFormat.parse(doc['shootDate']!);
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



  get sn => null;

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







  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late Future<Map<String, int>> _dashboardData;


  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final double screenHeight = MediaQuery
        .of(context)
        .size
        .height;

    const String uploadAssignmentSvg = 'lib/images/direct_upload.svg';
    return Scaffold(
      appBar: AppBar(
        title: const Center(
          child: Text(
            'NWIS',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              letterSpacing: 1,
            ),
          ),
        ),
        backgroundColor: Colors.lightBlueAccent,
        foregroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Assignments',
            onPressed: () async {
              await _fetchDocuments(); // ✅ Refresh when tapped
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Assignments refreshed'),
                 backgroundColor: Colors.green,
                ),
              );
            },
          ),
        ],
      ),



      drawer: AppDrawer(

        userName: widget.userName,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    "Today's Assignment",
                    style: TextStyle(
                      fontSize: screenWidth * 0.055, // Slightly larger font
                      fontWeight: FontWeight.w800,   // Extra bold
                    ),
                  ),
                ),
                SizedBox(height: screenWidth * 0.02),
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
                            vertical: screenWidth * 0.02,
                            horizontal: screenWidth * 0.01,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(5.0),
                          ),
                          child: Text(
                            _startDate == null || _endDate == null
                                ? 'Select Date Range'
                                : '${DateFormat('dd-MM-yyyy').format(_startDate!)} - ${DateFormat('dd-MM-yyyy').format(_endDate!)}',
                            style: TextStyle(fontSize: screenWidth * 0.04),
                          ),

                        ),
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.01),
                    // Expanded(
                    //   // child: TextField(
                    //   //   controller: _searchController,
                    //   //   decoration: InputDecoration(
                    //   //     hintText: 'Search...',
                    //   //     border: const OutlineInputBorder(),
                    //   //     suffixIcon: IconButton(
                    //   //       icon: const Icon(Icons.search), // Search icon
                    //   //       onPressed: () {
                    //   //         setState(() {
                    //   //           // Trigger rebuild to apply search filter
                    //   //         });
                    //   //       },
                    //   //     ),
                    //   //     contentPadding: EdgeInsets.symmetric(
                    //   //       vertical: screenWidth * 0.03,
                    //   //       horizontal: screenWidth * 0.03,
                    //   //     ),
                    //   //   ),
                    //   //   onSubmitted: (value) {
                    //   //     setState(() {
                    //   //       // Trigger rebuild to apply search filter on submit
                    //   //     });
                    //   //   },
                    //   //   style: TextStyle(fontSize: screenWidth * 0.04),
                    //   // ),
                    // ),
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
          // Conditional rendering based on loading/error/data
          _isLoading
              ? const Expanded(child: Center(child: CircularProgressIndicator()))
              : _errorMessage != null
              ? Expanded(child: Center(child: Text('Error: $_errorMessage', style: const TextStyle(color: Colors.red))))
              : _documents.isEmpty
              ? const Expanded(child: Center(child: Text('No uploaded documents found.')))
              : Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchDocuments, // Pull to refresh triggers this
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(), // Required for RefreshIndicator
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: screenWidth * 0.05,
                    dataRowMinHeight: screenWidth * 0.09,
                    dataRowMaxHeight: screenWidth * 0.14,
                    border: TableBorder.all(color: Colors.black),
                    columns: const [
                      DataColumn(label: Text('S.No', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('   Upload\nAssignment', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Story Id', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Title', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Category', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Shoot Type', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Assigned By', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Shoot Date', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Created Date', style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                    rows: _filteredDocuments.map((doc) {
                      return DataRow(cells: [
                        DataCell(Text(doc['sn'] ?? '')), // FIXED: 'i' → 'sn'
                        DataCell(
                          Center(
                            child: IconButton(
                              icon: SvgPicture.asset(
                                uploadAssignmentSvg,
                                width: 26,
                                height: 26,
                              ),
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => UploadFilePage(
                                      Story_Id: doc['storyId'],
                                      assignmentTitle: doc['title'],
                                    ),
                                  ),
                                );
                                if (result == true) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Assignment uploaded successfully!')),
                                  );
                                  await _fetchDocuments(); // ✅ Refresh after upload
                                }
                              },
                            ),
                          ),
                        ),
                        DataCell(Text(doc['storyId'] ?? '')),
                        DataCell(
                          SizedBox(
                            width: 350,
                            child: Text(
                              doc['title'] ?? '',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              softWrap: true,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ),
                        DataCell(Text(doc['category'] ?? '')),
                        DataCell(Text(doc['shootType'] ?? '')),
                        DataCell(Text(doc['assignedBy'] ?? '')),
                        DataCell(Text(doc['shootDate'] ?? '')),
                        DataCell(Text(doc['createdDate'] ?? '')),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),




        ],
      ),


    );
  }
}