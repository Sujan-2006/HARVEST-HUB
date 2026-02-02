import 'package:flutter/material.dart';
import 'package:harvest/core/constants/app_constants.dart';
import 'package:harvest/core/widgets/custom_widgets.dart';
import 'package:harvest/models/request_model.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({Key? key}) : super(key: key);

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFilter = 'All';

  final List<String> filters = ['All', 'Pending', 'Approved', 'Rejected', 'Completed'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Requests'),
        backgroundColor: AppColors.blue,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.white,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildActiveTab(),
          _buildHistoryTab(),
        ],
      ),
    );
  }

  Widget _buildActiveTab() {
    return Column(
      children: [
        _buildFilterChips(),
        Expanded(
          child: _buildRequestsList(showActive: true),
        ),
      ],
    );
  }

  Widget _buildHistoryTab() {
    return _buildRequestsList(showActive: false);
  }

  Widget _buildFilterChips() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingS),
      decoration: const BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.lightGray,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingM),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = filter == _selectedFilter;
          return Padding(
            padding: const EdgeInsets.only(right: AppDimensions.paddingS),
            child: FilterChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              selectedColor: AppColors.blue,
              labelStyle: TextStyle(
                color: isSelected ? AppColors.white : AppColors.darkGray,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRequestsList({required bool showActive}) {
    final requests = _getSampleRequests();

    final filteredRequests = requests.where((r) {
      // Filter by active/history
      final isActive = r.status == 'pending' || r.status == 'approved';
      if (showActive && !isActive) return false;
      if (!showActive && isActive) return false;

      // Filter by selected status
      if (_selectedFilter != 'All' &&
          r.status.toLowerCase() != _selectedFilter.toLowerCase()) {
        return false;
      }

      return true;
    }).toList();

    if (filteredRequests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              showActive ? Icons.inbox : Icons.history,
              size: 64,
              color: AppColors.mediumGray,
            ),
            const SizedBox(height: 16),
            Text(
              showActive ? 'No active requests' : 'No history yet',
              style: AppTextStyles.bodyLarge.copyWith(color: AppColors.mediumGray),
            ),
            const SizedBox(height: 8),
            Text(
              showActive
                  ? 'Browse donations and submit requests'
                  : 'Your completed requests will appear here',
              style: AppTextStyles.caption.copyWith(color: AppColors.mediumGray),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      itemCount: filteredRequests.length,
      itemBuilder: (context, index) {
        final request = filteredRequests[index];
        return _buildRequestCard(request);
      },
    );
  }

  Widget _buildRequestCard(DonationRequest request) {
    final statusColor = DonationRequest.getStatusColor(request.status);
    final statusIcon = DonationRequest.getStatusIcon(request.status);
    final statusText = DonationRequest.getStatusText(request.status);
    final daysSince = DateTime.now().difference(request.requestDate).inDays;

    return CustomCard(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingM),
      child: InkWell(
        onTap: () => _showRequestDetails(request),
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 14, color: statusColor),
                            const SizedBox(width: 4),
                            Text(
                              statusText.toUpperCase(),
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        daysSince == 0 ? 'Today' : '$daysSince days ago',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.mediumGray,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert, size: 20),
                  onPressed: () => _showOptionsMenu(request),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),

            const SizedBox(height: AppDimensions.paddingS),

            // Donation info
            Row(
              children: [
                Text(_getCategoryEmoji(request.donationCategory), style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.donationTitle,
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.person, size: 14, color: AppColors.mediumGray),
                          const SizedBox(width: 4),
                          Text(
                            'Donor: ${request.donorName}',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (request.message.isNotEmpty) ...[
              const SizedBox(height: AppDimensions.paddingS),
              Container(
                padding: const EdgeInsets.all(AppDimensions.paddingS),
                decoration: BoxDecoration(
                  color: AppColors.lightGray.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.message, size: 14, color: AppColors.mediumGray),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        request.message,
                        style: AppTextStyles.caption,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Status-specific info
            if (request.status == 'approved' && request.scheduledPickupDate != null) ...[
              const SizedBox(height: AppDimensions.paddingM),
              Container(
                padding: const EdgeInsets.all(AppDimensions.paddingS),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                  border: Border.all(color: AppColors.success.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event, size: 16, color: AppColors.success),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pickup Scheduled',
                            style: TextStyle(
                              color: AppColors.success,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _formatDate(request.scheduledPickupDate!),
                            style: const TextStyle(
                              color: AppColors.success,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => _showPickupDetails(request),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        minimumSize: Size.zero,
                      ),
                      child: const Text('Details', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ],

            if (request.status == 'rejected' && request.donorResponse != null) ...[
              const SizedBox(height: AppDimensions.paddingM),
              Container(
                padding: const EdgeInsets.all(AppDimensions.paddingS),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info, size: 14, color: AppColors.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        request.donorResponse!,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 11,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Action buttons for pending
            if (request.status == 'pending') ...[
              const SizedBox(height: AppDimensions.paddingM),
              Row(
                children: [
                  Expanded(
                    child: CustomOutlineButton(
                      text: 'Edit Request',
                      onPressed: () => _editRequest(request),

                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CustomButton(
                      text: 'Cancel Request',
                      onPressed: () => _cancelRequest(request),
                      backgroundColor: AppColors.error,
                      isFullWidth: true,

                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showRequestDetails(DonationRequest request) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.lightGray,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: DonationRequest.getStatusColor(request.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      DonationRequest.getStatusIcon(request.status),
                      color: DonationRequest.getStatusColor(request.status),
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DonationRequest.getStatusText(request.status),
                          style: AppTextStyles.heading3.copyWith(
                            color: DonationRequest.getStatusColor(request.status),
                          ),
                        ),
                        Text(
                          'Request ID: ${request.id}',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              const Text('Donation Details', style: AppTextStyles.bodyLarge),
              const SizedBox(height: 12),
              _buildDetailRow('Item', request.donationTitle),
              _buildDetailRow('Category', request.donationCategory),
              _buildDetailRow('Donor', request.donorName),

              const SizedBox(height: 16),
              const Text('Request Details', style: AppTextStyles.bodyLarge),
              const SizedBox(height: 12),
              _buildDetailRow('Submitted', _formatDate(request.requestDate)),

              if (request.responseDate != null)
                _buildDetailRow('Response Date', _formatDate(request.responseDate!)),

              if (request.message.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text('Your Message:', style: AppTextStyles.caption),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lightGray.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(request.message, style: AppTextStyles.bodyMedium),
                ),
              ],

              if (request.pickupAddress != null) ...[
                const SizedBox(height: 16),
                const Text('Pickup Location', style: AppTextStyles.bodyLarge),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: AppColors.primaryGreen),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(request.pickupAddress!, style: AppTextStyles.bodyMedium),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              if (request.status == 'approved')
                CustomButton(
                  text: 'Contact Donor',
                  onPressed: () {
                    Navigator.pop(context);
                    // Navigate to chat
                  },
                  icon: Icons.message,
                  isFullWidth: true,
                ),

              if (request.status == 'pending')
                Row(
                  children: [
                    Expanded(
                      child: CustomOutlineButton(
                        text: 'Cancel',
                        onPressed: () {
                          Navigator.pop(context);
                          _cancelRequest(request);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomButton(
                        text: 'Edit',
                        onPressed: () {
                          Navigator.pop(context);
                          _editRequest(request);
                        },
                        isFullWidth: true,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w500),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  void _showPickupDetails(DonationRequest request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pickup Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow(Icons.event, 'Date', _formatDate(request.scheduledPickupDate!)),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.location_on, 'Address', request.pickupAddress ?? 'Not specified'),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.person, 'Donor', request.donorName),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Open map or contact
            },
            child: const Text('Get Directions'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primaryGreen),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.caption),
              Text(value, style: AppTextStyles.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }

  void _showOptionsMenu(DonationRequest request) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (request.status == 'pending') ...[
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Edit Request'),
                onTap: () {
                  Navigator.pop(context);
                  _editRequest(request);
                },
              ),
              ListTile(
                leading: const Icon(Icons.cancel, color: AppColors.error),
                title: const Text('Cancel Request', style: TextStyle(color: AppColors.error)),
                onTap: () {
                  Navigator.pop(context);
                  _cancelRequest(request);
                },
              ),
            ],
            if (request.status == 'approved')
              ListTile(
                leading: const Icon(Icons.message),
                title: const Text('Contact Donor'),
                onTap: () {
                  Navigator.pop(context);
                  // Navigate to chat
                },
              ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share'),
              onTap: () {
                Navigator.pop(context);
                // Share functionality
              },
            ),
            if (request.status == 'completed' || request.status == 'rejected')
              ListTile(
                leading: const Icon(Icons.delete, color: AppColors.error),
                title: const Text('Delete', style: TextStyle(color: AppColors.error)),
                onTap: () {
                  Navigator.pop(context);
                  _deleteRequest(request);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _editRequest(DonationRequest request) {
    // Navigate to edit screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit request feature coming soon')),
    );
  }

  void _cancelRequest(DonationRequest request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Request?'),
        content: const Text('Are you sure you want to cancel this request?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                // Update status - will connect to Firebase later
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Request cancelled')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  void _deleteRequest(DonationRequest request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Request?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Delete from Firebase
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Request deleted')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _getCategoryEmoji(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return '🍎';
      case 'clothes':
        return '👕';
      case 'electronics':
        return '📱';
      case 'books':
        return '📚';
      case 'furniture':
        return '🛋️';
      default:
        return '📦';
    }
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  List<DonationRequest> _getSampleRequests() {
    return [
      DonationRequest(
        id: 'REQ001',
        donationId: 'DON001',
        donationTitle: 'Fresh Vegetables Pack',
        donationCategory: 'Food',
        recipientId: 'rec1',
        recipientName: 'Current User',
        donorId: 'donor1',
        donorName: 'John Doe',
        status: 'approved',
        message: 'We need this for our community kitchen serving 50 families daily.',
        requestDate: DateTime.now().subtract(const Duration(days: 3)),
        responseDate: DateTime.now().subtract(const Duration(days: 1)),
        scheduledPickupDate: DateTime.now().add(const Duration(days: 2)),
        pickupAddress: '123 Main Street, Chennai - 600001',
        donorResponse: 'Happy to help! Please collect between 9 AM - 5 PM',
      ),
      DonationRequest(
        id: 'REQ002',
        donationId: 'DON002',
        donationTitle: 'Winter Clothes Bundle',
        donationCategory: 'Clothes',
        recipientId: 'rec1',
        recipientName: 'Current User',
        donorId: 'donor2',
        donorName: 'Sarah Smith',
        status: 'pending',
        message: 'These would help homeless people in our shelter.',
        requestDate: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      DonationRequest(
        id: 'REQ003',
        donationId: 'DON003',
        donationTitle: 'Educational Books Set',
        donationCategory: 'Books',
        recipientId: 'rec1',
        recipientName: 'Current User',
        donorId: 'donor3',
        donorName: 'Mike Johnson',
        status: 'rejected',
        message: 'Need these books for our rural school library.',
        requestDate: DateTime.now().subtract(const Duration(days: 7)),
        responseDate: DateTime.now().subtract(const Duration(days: 6)),
        donorResponse: 'Sorry, already promised to another organization.',
      ),
      DonationRequest(
        id: 'REQ004',
        donationId: 'DON004',
        donationTitle: 'Old Furniture Set',
        donationCategory: 'Furniture',
        recipientId: 'rec1',
        recipientName: 'Current User',
        donorId: 'donor4',
        donorName: 'Emma Brown',
        status: 'completed',
        message: 'Perfect for our new community center!',
        requestDate: DateTime.now().subtract(const Duration(days: 15)),
        responseDate: DateTime.now().subtract(const Duration(days: 14)),
        scheduledPickupDate: DateTime.now().subtract(const Duration(days: 10)),
        pickupAddress: '456 Park Avenue, Chennai - 600002',
      ),
    ];
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}