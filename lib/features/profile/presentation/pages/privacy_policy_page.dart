import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Privacy Policy',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader('Privacy Policy'),
              const SizedBox(height: 8),
              Text(
                'Last Updated: April 18, 2026',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 24),

              _buildSection(
                title: '1. INTRODUCTION',
                content:
                    'ABIDANT ("we", "our", or "us") is committed to protecting your privacy. This Privacy Policy explains our practices regarding the collection, use, and disclosure of information that we receive from you when you use our dental appointment booking application.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '2. INFORMATION WE COLLECT',
                content:
                    'We collect information you provide directly to us, such as when you create an account, book an appointment, or contact customer support. This information includes:',
                bulletPoints: [
                  'Personal Information: Full name, email address, phone number, date of birth',
                  'Medical Information: Medical history, allergies, medications, blood type, dental records',
                  'Payment Information: Credit card details, billing address (processed securely)',
                  'Location Information: Address and geographic location for appointment scheduling',
                  'Device Information: Device type, operating system, unique device identifiers',
                ],
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '3. HOW WE USE YOUR INFORMATION',
                content:
                    'We use the information we collect for the following purposes:',
                bulletPoints: [
                  'To provide and maintain our service',
                  'To schedule and manage your dental appointments',
                  'To send appointment reminders and follow-up communications',
                  'To process payments and billing',
                  'To provide customer support and respond to your inquiries',
                  'To improve and personalize your experience',
                  'To monitor and analyze usage patterns and trends',
                  'To comply with legal obligations',
                  'To detect and prevent fraudulent activities',
                ],
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '4. HIPAA COMPLIANCE',
                content:
                    'As a healthcare-related application, ABIDANT complies with the Health Insurance Portability and Accountability Act (HIPAA). Your protected health information is stored securely and is only accessible to authorized dental professionals and support staff. We implement administrative, physical, and technical safeguards to protect your medical information from unauthorized access.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '5. DATA SECURITY',
                content:
                    'We employ industry-standard security measures to protect your information, including:',
                bulletPoints: [
                  'End-to-end encryption for sensitive data transmission',
                  'Secure servers with advanced firewalls',
                  'Regular security audits and penetration testing',
                  'Access controls and authentication protocols',
                  'Secure password storage using bcrypt hashing',
                  'Regular backups to prevent data loss',
                ],
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '6. SHARING OF INFORMATION',
                content:
                    'We do not sell, trade, or rent your personal information to third parties. However, we may share your information with:',
                bulletPoints: [
                  'Dental professionals providing treatment or consultation',
                  'Payment processors for transaction processing',
                  'Customer support providers assisting with inquiries',
                  'Business analytics providers for service improvement',
                  'Legal authorities when required by law',
                ],
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '7. RETENTION OF DATA',
                content:
                    'We retain your personal information for as long as your account is active or as needed to provide you with services. Medical records are retained in accordance with applicable healthcare regulations and professional standards. You may request deletion of your account and associated data by contacting us, subject to legal retention requirements.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '8. YOUR PRIVACY RIGHTS',
                content:
                    'You have the right to:',
                bulletPoints: [
                  'Access your personal and medical information',
                  'Correct or update inaccurate data',
                  'Delete your account and associated data',
                  'Opt-out of marketing communications',
                  'Request a portable copy of your data',
                  'Withdraw consent for data processing',
                ],
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '9. COOKIES AND TRACKING',
                content:
                    'Our application uses cookies and similar tracking technologies to enhance your experience. You can control cookie preferences through your device settings. These cookies help us understand your usage patterns, improve our service, and provide personalized recommendations.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '10. THIRD-PARTY LINKS',
                content:
                    'Our application may contain links to third-party websites and services. We are not responsible for the privacy practices of these external services. We encourage you to review their privacy policies before providing any information.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '11. CHILDREN\'S PRIVACY',
                content:
                    'ABIDANT is not intended for children under the age of 18. We do not knowingly collect personal information from children. If we become aware that we have collected information from a child, we will take steps to delete such information and terminate the child\'s account.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '12. UPDATES TO THIS POLICY',
                content:
                    'We may update this Privacy Policy periodically to reflect changes in our practices or legal requirements. We will notify you of any material changes by posting the updated policy on our application and updating the "Last Updated" date. Your continued use of the service after any changes constitutes your acceptance of the updated policy.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '13. CONTACT US',
                content:
                    'If you have questions about this Privacy Policy or our privacy practices, please contact us:',
                bulletPoints: [
                  'Email: privacy@abidant.com',
                  'Phone: +1 (555) 123-4567',
                  'Address: 123 Dental Street, Suite 100, Dental City, DC 12345',
                ],
              ),
              const SizedBox(height: 32),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Privacy Matters',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'We are committed to maintaining your trust and protecting your personal and medical information. Your privacy is our priority.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String content,
    List<String>? bulletPoints,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[700],
            height: 1.6,
          ),
        ),
        if (bulletPoints != null) ...[
          const SizedBox(height: 8),
          ...bulletPoints.map((point) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6, left: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '• ',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      point,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[700],
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ],
    );
  }
}
