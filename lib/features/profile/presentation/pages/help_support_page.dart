import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class HelpSupportPage extends StatefulWidget {
  const HelpSupportPage({super.key});

  @override
  State<HelpSupportPage> createState() => _HelpSupportPageState();
}

class _HelpSupportPageState extends State<HelpSupportPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7FAFA),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/logo.png', width: 22, height: 22),
            const SizedBox(width: 8),
            const Text(
              'ABIDANT',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Column(
                children: [
                  Text(
                    'Help & Support',
                    style: TextStyle(
                      color: Color(0xFF0E5960),
                      fontWeight: FontWeight.w800,
                      fontSize: 28 / 1.2,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'We are here to help you',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              height: 220,
              decoration: BoxDecoration(
                color: const Color(0xFFE5F4F3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/images/help.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.topCenter,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(
                      Icons.support_agent_rounded,
                      color: AppColors.primary,
                      size: 56,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'How can we help you?',
              style: TextStyle(
                color: Color(0xFF184F53),
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 8),
            _supportTile(
              icon: Icons.phone_in_talk_outlined,
              title: 'Contact Us',
              subtitle: 'Call or WhatsApp us',
              onTap: () => _showSimpleMessage('Contact us at +91 98765 43210'),
            ),
            _supportTile(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'Chat with Us',
              subtitle: 'We usually reply in a few minutes',
              onTap: () => _showSimpleMessage('Live chat will be available soon.'),
            ),
            _supportTile(
              icon: Icons.help_outline_rounded,
              title: 'FAQs',
              subtitle: 'Find answers to common questions',
              onTap: _openFaqsSheet,
            ),
            _supportTile(
              icon: Icons.report_problem_outlined,
              title: 'Report an Issue',
              subtitle: 'Let us know if you face any problem',
              onTap: _openReportIssueSheet,
            ),
            _supportTile(
              icon: Icons.rate_review_outlined,
              title: 'Feedback',
              subtitle: 'Help us improve our services',
              onTap: _openFeedbackSheet,
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFDDF1F1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Emergency?',
                          style: TextStyle(
                            color: Color(0xFF145357),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'For urgent dental care, please call us immediately.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: 92,
                          child: ElevatedButton.icon(
                            onPressed: () => _showSimpleMessage(
                              'Calling emergency support...',
                            ),
                            icon: const Icon(Icons.call_rounded, size: 14),
                            label: const Text(
                              'Call Now',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              minimumSize: Size.zero,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Image.asset(
                    'assets/images/emerency.png',
                    width: 74,
                    height: 74,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.medical_information_outlined,
                      color: AppColors.primary,
                      size: 42,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _supportTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE3EAEA)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF6F5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(icon, size: 16, color: AppColors.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Color(0xFF184F53),
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF2D4A4C),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSimpleMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _openFaqsSheet() {
    final faqs = <Map<String, String>>[
      {
        'q': 'How can I reschedule my appointment?',
        'a': 'Go to Appointments History and tap Reschedule on any booking.',
      },
      {
        'q': 'How quickly can I get support?',
        'a': 'Chat support usually responds within a few minutes.',
      },
      {
        'q': 'Can I update my profile details?',
        'a': 'Yes, open My Profile from sidebar and tap Edit Profile.',
      },
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'FAQs',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF184F53),
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            ...faqs.map(
              (item) => ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(item['q']!),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        item['a']!,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openReportIssueSheet() {
    String selectedIssue = 'Appointment issue';
    final detailsController = TextEditingController();
    final issues = [
      'Appointment issue',
      'Payment issue',
      'App bug',
      'Profile issue',
      'Other',
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Report an Issue',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF184F53),
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Select issue type',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: issues
                    .map(
                      (issue) => ChoiceChip(
                        label: Text(issue),
                        selected: selectedIssue == issue,
                        onSelected: (_) => setModalState(() {
                          selectedIssue = issue;
                        }),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: detailsController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Describe your issue...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _showSimpleMessage('Issue submitted: $selectedIssue');
                  },
                  child: const Text('Submit Issue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openFeedbackSheet() {
    final feedbackController = TextEditingController();
    int rating = 4;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Feedback',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF184F53),
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              const Text('Rate your experience'),
              const SizedBox(height: 8),
              Row(
                children: List.generate(5, (index) {
                  final star = index + 1;
                  return IconButton(
                    onPressed: () => setModalState(() => rating = star),
                    icon: Icon(
                      star <= rating ? Icons.star_rounded : Icons.star_border_rounded,
                      color: Colors.amber,
                    ),
                  );
                }),
              ),
              TextField(
                controller: feedbackController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Enter your feedback...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _showSimpleMessage('Thanks for your feedback!');
                  },
                  child: const Text('Submit Feedback'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
