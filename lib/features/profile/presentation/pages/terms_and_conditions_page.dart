import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class TermsAndConditionsPage extends StatelessWidget {
  const TermsAndConditionsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Terms & Conditions',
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
              _buildHeader('Terms & Conditions'),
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
                title: '1. ACCEPTANCE OF TERMS',
                content:
                    'By accessing and using the ABIDANT application, you accept and agree to be bound by the terms and provision of this agreement. If you do not agree to abide by the above, please do not use this service.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '2. USE LICENSE',
                content:
                    'Permission is granted to temporarily download one copy of the materials (information or software) on ABIDANT\'s application for personal, non-commercial transitory viewing only. This is the grant of a license, not a transfer of title, and under this license you may not:',
                bulletPoints: [
                  'Modifying or copying the materials',
                  'Using the materials for any commercial purpose or for any public display',
                  'Attempting to decompile or reverse engineer any software contained on the application',
                  'Removing any copyright or other proprietary notations from the materials',
                  'Transferring the materials to another person or "mirroring" the materials on any other server',
                  'Violating any applicable laws or regulations',
                ],
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '3. DISCLAIMER',
                content:
                    'The materials on ABIDANT\'s application are provided on an \'as is\' basis. ABIDANT makes no warranties, expressed or implied, and hereby disclaims and negates all other warranties including, without limitation, implied warranties or conditions of merchantability, fitness for a particular purpose, or non-infringement of intellectual property or other violation of rights.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '4. LIMITATIONS',
                content:
                    'In no event shall ABIDANT or its suppliers be liable for any damages (including, without limitation, damages for loss of data or profit, or due to business interruption) arising out of the use or inability to use the materials on ABIDANT\'s application, even if ABIDANT or an authorized representative has been notified orally or in writing of the possibility of such damage.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '5. ACCURACY OF MATERIALS',
                content:
                    'The materials appearing on ABIDANT\'s application could include technical, typographical, or photographic errors. ABIDANT does not warrant that any of the materials on the application are accurate, complete, or current. ABIDANT may make changes to the materials contained on the application at any time without notice.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '6. LINKS',
                content:
                    'ABIDANT has not reviewed all of the sites linked to its application and is not responsible for the contents of any such linked site. The inclusion of any link does not imply endorsement by ABIDANT of the site. Use of any such linked website is at the user\'s own risk.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '7. MODIFICATIONS',
                content:
                    'ABIDANT may revise these terms of service for the application at any time without notice. By using this application, you are agreeing to be bound by the then current version of these terms of service.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '8. GOVERNING LAW',
                content:
                    'These terms and conditions are governed by and construed in accordance with the laws of the jurisdiction in which ABIDANT operates, and you irrevocably submit to the exclusive jurisdiction of the courts in that location.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '9. APPOINTMENT SCHEDULING',
                content:
                    'Users acknowledge that appointment scheduling is subject to availability and confirmation by ABIDANT dental professionals. ABIDANT reserves the right to cancel or reschedule appointments as necessary. Cancellations made less than 24 hours before the scheduled appointment time may result in a cancellation fee.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '10. MEDICAL INFORMATION',
                content:
                    'Users agree to provide accurate and complete medical information. ABIDANT is not responsible for any adverse effects resulting from incomplete or inaccurate health information provided by the user. All medical information is kept confidential and used solely for treatment purposes in compliance with HIPAA regulations.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '11. PAYMENT TERMS',
                content:
                    'Payment is due at the time of service. ABIDANT accepts all major credit cards and insurance plans. Users agree to pay all fees and charges incurred through their use of the service. Refunds will be issued in accordance with our refund policy.',
              ),
              const SizedBox(height: 16),

              _buildSection(
                title: '12. USER CONDUCT',
                content:
                    'Users agree not to engage in any conduct that restricts or inhibits anyone\'s use or enjoyment of the service. This includes but is not limited to:',
                bulletPoints: [
                  'Harassing or causing distress or inconvenience to any person',
                  'Transmitting obscene or offensive content',
                  'Disrupting the normal flow of dialogue within ABIDANT\'s application',
                  'Attempting to gain unauthorized access to ABIDANT\'s systems',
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Questions?',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'If you have any questions about these Terms & Conditions, please contact our support team at support@abidant.com or call +1 (555) 123-4567.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[700],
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
