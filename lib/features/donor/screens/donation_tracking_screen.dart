import 'package:flutter/material.dart';
import 'package:harvest/core/constants/app_constants.dart';
import 'package:harvest/core/widgets/custom_widgets.dart';
import 'package:harvest/models/donation_model.dart';

class DonationTrackingScreen extends StatefulWidget {
  const DonationTrackingScreen({Key? key}) : super(key: key);

  @override
  State<DonationTrackingScreen> createState() => _DonationTrackingScreenState();
}

class _DonationTrackingScreenState extends State<DonationTrackingScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFilter = 'All';

  final List<String> filters = ['All', 'Active', 'Matched', 'Completed', 'Cancelled'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Donations'),
        backgroundColor: AppColors.primaryGreen,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.white,
          tabs: const [
            Tab(text: 'My Donations'),
            Tab(text: 'Analytics'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDonationsTab(),
          _buildAnalyticsTab(),
        ],
      ),
    );
  }

  Widget _buildDonationsTab() {
    return Column(
      children: [
        _buildFilterChips(),
        Expanded(
          child: _buildDonationsList(),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingS),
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
              selectedColor: AppColors.primaryGreen,
              labelStyle: TextStyle(
                color: isSelected ? AppColors.white : AppColors.darkGray,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDonationsList() {
    // Sample data - replace with real Firebase data
    final donations = _getSampleDonations();

    final filteredDonations = _selectedFilter == 'All'
        ? donations
        : donations.where((d) => d.status.toLowerCase() == _selectedFilter.toLowerCase()).toList();

    if (filteredDonations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: AppColors.mediumGray),
            const SizedBox(height: 16),
            Text(
              'No donations found',
              style: AppTextStyles.bodyLarge.copyWith(color: AppColors.mediumGray),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      itemCount: filteredDonations.length,
      itemBuilder: (context, index) {
        final donation = filteredDonations[index];
        return _buildDonationCard(donation);
      },
    );
  }

  Widget _buildDonationCard(Donation donation) {
    final statusColor = Donation.getStatusColor(donation.status);
    final statusIcon = Donation.getStatusIcon(donation.status);
    final daysSince = DateTime.now().difference(donation.postedDate).inDays;

    return CustomCard(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingM),
      child: InkWell(
        onTap: () => _showDonationDetails(donation),
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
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
                          Icon(statusIcon, size: 16, color: statusColor),
                          const SizedBox(width: 4),
                          Text(
                            donation.status.toUpperCase(),
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$daysSince days ago',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mediumGray,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert),
                  onPressed: () => _showOptionsMenu(donation),
                ),
              ],
            ),

            const SizedBox(height: AppDimensions.paddingS),

            // Title and category
            Row(
              children: [
                Text(_getCategoryEmoji(donation.category), style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        donation.title,
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${donation.category} • ${donation.quantity}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppDimensions.paddingM),

            // Stats row
            Row(
              children: [
                _buildStatItem(Icons.visibility, '${donation.views}', 'Views'),
                const SizedBox(width: 24),
                _buildStatItem(Icons.favorite, '${donation.requests}', 'Requests'),
                if (donation.recipientName != null) ...[
                  const SizedBox(width: 24),
                  _buildStatItem(Icons.person, donation.recipientName!, 'Recipient'),
                ],
              ],
            ),

            if (donation.status == 'matched' && donation.pickupDate != null) ...[
              const SizedBox(height: AppDimensions.paddingM),
              Container(
                padding: const EdgeInsets.all(AppDimensions.paddingS),
                decoration: BoxDecoration(
                  color: AppColors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.schedule, size: 16, color: AppColors.orange),
                    const SizedBox(width: 8),
                    Text(
                      'Pickup scheduled: ${_formatDate(donation.pickupDate!)}',
                      style: const TextStyle(
                        color: AppColors.orange,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.mediumGray),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.mediumGray,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAnalyticsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your Impact', style: AppTextStyles.heading2),
          const SizedBox(height: AppDimensions.paddingL),

          Row(
            children: [
              Expanded(
                child: _buildAnalyticsCard(
                  '15',
                  'Total Donations',
                  Icons.card_giftcard,
                  AppColors.primaryGreen,
                ),
              ),
              const SizedBox(width: AppDimensions.paddingM),
              Expanded(
                child: _buildAnalyticsCard(
                  '12',
                  'Completed',
                  Icons.check_circle,
                  AppColors.success,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.paddingM),

          Row(
            children: [
              Expanded(
                child: _buildAnalyticsCard(
                  '247',
                  'Total Views',
                  Icons.visibility,
                  AppColors.blue,
                ),
              ),
              const SizedBox(width: AppDimensions.paddingM),
              Expanded(
                child: _buildAnalyticsCard(
                  '45',
                  'Total Requests',
                  Icons.favorite,
                  AppColors.error,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.paddingL),

          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Most Donated Categories', style: AppTextStyles.bodyLarge),
                const SizedBox(height: 16),
                _buildCategoryBar('Food', 8, AppColors.orange),
                _buildCategoryBar('Clothes', 5, AppColors.blue),
                _buildCategoryBar('Books', 2, AppColors.primaryGreen),
              ],
            ),
          ),

          const SizedBox(height: AppDimensions.paddingM),

          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Recent Activity', style: AppTextStyles.bodyLarge),
                    TextButton(
                      onPressed: () {},
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildActivityItem('Fresh Vegetables matched with recipient', '2 hours ago'),
                _buildActivityItem('New request on Winter Clothes', '5 hours ago'),
                _buildActivityItem('Books donation completed', '1 day ago'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsCard(String value, String label, IconData icon, Color color) {
    return CustomCard(
      child: Column(
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBar(String category, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(category, style: AppTextStyles.bodyMedium),
              Text('$count', style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: count / 10,
            backgroundColor: AppColors.lightGray,
            color: color,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(String text, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.primaryGreen,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: AppTextStyles.bodyMedium),
                Text(time, style: AppTextStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDonationDetails(Donation donation) {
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
              Text(donation.title, style: AppTextStyles.heading2),
              const SizedBox(height: 8),
              Text(donation.category, style: AppTextStyles.caption),
              const SizedBox(height: 16),
              Text(donation.description, style: AppTextStyles.bodyMedium),
              const SizedBox(height: 16),
              _buildDetailRow('Quantity', donation.quantity),
              _buildDetailRow('Condition', donation.condition),
              _buildDetailRow('Location', donation.location),
              _buildDetailRow('Posted', _formatDate(donation.postedDate)),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: CustomOutlineButton(
                      text: 'Edit',
                      onPressed: () {
                        Navigator.pop(context);
                        // Navigate to edit screen
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: 'Mark Complete',
                      onPressed: () {
                        Navigator.pop(context);
                        // Mark as complete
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
        children: [
          Text(label, style: AppTextStyles.caption),
          Text(value, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _showOptionsMenu(Donation donation) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Donation'),
              onTap: () {
                Navigator.pop(context);
                // Navigate to edit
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
            if (donation.status == 'active')
              ListTile(
                leading: const Icon(Icons.pause_circle, color: AppColors.orange),
                title: const Text('Pause Donation'),
                onTap: () {
                  Navigator.pop(context);
                  // Pause donation
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete, color: AppColors.error),
              title: const Text('Delete', style: TextStyle(color: AppColors.error)),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(donation);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(Donation donation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Donation?'),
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
                const SnackBar(content: Text('Donation deleted')),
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
    return '${date.day}/${date.month}/${date.year}';
  }

  List<Donation> _getSampleDonations() {
    return [
      Donation(
        id: '1',
        title: 'Fresh Vegetables Pack',
        description: '5kg mixed fresh vegetables from farm',
        category: 'Food',
        quantity: '5 kg',
        condition: 'Excellent',
        donorId: 'donor1',
        donorName: 'John Doe',
        location: 'Chennai',
        status: 'matched',
        postedDate: DateTime.now().subtract(const Duration(days: 2)),
        views: 45,
        requests: 8,
        recipientId: 'rec1',
        recipientName: 'NGO Helper',
        pickupDate: DateTime.now().add(const Duration(days: 1)),
      ),
      Donation(
        id: '2',
        title: 'Winter Clothes Bundle',
        description: '10 pieces of winter clothing in good condition',
        category: 'Clothes',
        quantity: '10 pieces',
        condition: 'Good',
        donorId: 'donor1',
        donorName: 'John Doe',
        location: 'Chennai',
        status: 'active',
        postedDate: DateTime.now().subtract(const Duration(days: 5)),
        views: 67,
        requests: 12,
      ),
      Donation(
        id: '3',
        title: 'Educational Books Set',
        description: 'Collection of NCERT books for class 10',
        category: 'Books',
        quantity: '15 books',
        condition: 'Like New',
        donorId: 'donor1',
        donorName: 'John Doe',
        location: 'Chennai',
        status: 'completed',
        postedDate: DateTime.now().subtract(const Duration(days: 10)),
        views: 89,
        requests: 15,
        recipientId: 'rec2',
        recipientName: 'School Aid',
      ),
    ];
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}