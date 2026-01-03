import 'package:flutter/material.dart';

class ProductPage extends StatelessWidget {
  const ProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        automaticallyImplyLeading: false,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black, Color(0xFF0A0A0A)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Product Header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF3350FF).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    // Product Icon
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: const Color(0xFF3350FF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(
                          color: const Color(0xFF3350FF),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.medical_services,
                        size: 50,
                        color: Color(0xFF3350FF),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Product Name
                    Text(
                      'GamaProsthetics X1',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Product Subtitle
                    Text(
                      'Advanced Robotic Prosthetic Arm',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF3350FF),
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Price
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3350FF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: const Color(0xFF3350FF),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '\$1,999.99',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: const Color(0xFF3350FF),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Product Description
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF3350FF).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.description,
                          color: const Color(0xFF3350FF),
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Description',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    Text(
                      'The GamaProsthetics X1 represents the cutting edge of prosthetic technology, '
                      'combining advanced robotics, AI-powered control systems, and precision engineering. '
                      'This revolutionary prosthetic arm provides natural movement, intuitive control, '
                      'and enhanced functionality for users seeking the highest quality of life.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white70,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Technical Specifications
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF3350FF).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.settings,
                          color: const Color(0xFF3350FF),
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Technical Specifications',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    _buildSpecItem(
                      context,
                      'Weight',
                      '450g',
                      Icons.fitness_center,
                    ),
                    
                    _buildSpecItem(
                      context,
                      'Battery Life',
                      'Up to 18 hours',
                      Icons.battery_charging_full,
                    ),
                    
                    _buildSpecItem(
                      context,
                      'Control Method',
                      'EMG + AI Vision',
                      Icons.psychology,
                    ),
                    
                    _buildSpecItem(
                      context,
                      'Material',
                      'Titanium + Carbon Fiber',
                      Icons.construction,
                    ),
                    
                    _buildSpecItem(
                      context,
                      'Connectivity',
                      'Bluetooth 5.0 + WiFi',
                      Icons.wifi,
                    ),
                    
                    _buildSpecItem(
                      context,
                      'Water Resistance',
                      'IP67 Certified',
                      Icons.water_drop,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Key Features
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF3350FF).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: const Color(0xFF3350FF),
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Key Features',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    _buildFeatureItem(
                      context,
                      'AI-Powered Movement',
                      'Advanced machine learning algorithms for natural, fluid motion',
                    ),
                    
                    _buildFeatureItem(
                      context,
                      'EMG Signal Processing',
                      'Real-time neural signal interpretation for intuitive control',
                    ),
                    
                    _buildFeatureItem(
                      context,
                      '3D Vision System',
                      'Computer vision integration for object recognition and manipulation',
                    ),
                    
                    _buildFeatureItem(
                      context,
                      'Customizable Grip Patterns',
                      'Adaptive grip strength and pattern recognition',
                    ),
                    
                    _buildFeatureItem(
                      context,
                      'Mobile App Control',
                      'Comprehensive mobile application for settings and monitoring',
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // TODO: Implement order placement functionality
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3350FF),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_cart),
                          SizedBox(width: 8),
                          Text('Order Now'),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        // TODO: Implement contact support functionality
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF3350FF),
                        side: const BorderSide(color: Color(0xFF3350FF)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.support_agent),
                          SizedBox(width: 8),
                          Text('Contact Support'),
                        ],
                      ),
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

  Widget _buildSpecItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF3350FF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF3350FF),
              size: 20,
            ),
          ),
          
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(
    BuildContext context,
    String title,
    String description,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF3350FF),
              shape: BoxShape.circle,
            ),
          ),
          
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
