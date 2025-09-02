import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/measurement_data.dart';
import '../services/measurement_data_service.dart';
import '../utils/app_utils.dart';

class GrowthChartPage extends StatefulWidget {
  const GrowthChartPage({super.key});

  @override
  State<GrowthChartPage> createState() => _GrowthChartPageState();
}

class _GrowthChartPageState extends State<GrowthChartPage> {
  final MeasurementDataService _measurementDataService = MeasurementDataService();
  final TextEditingController _searchController = TextEditingController();
  
  List<MeasurementData> _allMeasurementData = [];
  List<String> _peopleWithMultipleMeasurements = [];
  List<String> _filteredPeople = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMeasurementData();
    _searchController.addListener(_filterPeople);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMeasurementData() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final measurementData = await _measurementDataService.getAllMeasurementData();
      final uniquePersonNames = await _measurementDataService.getUniquePersonNames();

      // Filter people with more than 1 measurement
      final peopleWithMultipleMeasurements = <String>[];
      for (final personName in uniquePersonNames) {
        final personMeasurements = measurementData
            .where((data) => data.personName.toLowerCase().trim() == personName.toLowerCase().trim())
            .toList();
        if (personMeasurements.length > 1) {
          peopleWithMultipleMeasurements.add(personName);
        }
      }

      if (mounted) {
        setState(() {
          _allMeasurementData = measurementData;
          _peopleWithMultipleMeasurements = peopleWithMultipleMeasurements;
          _filteredPeople = peopleWithMultipleMeasurements;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        AppUtils.showErrorPopup(context, 'Error loading measurement data: $e');
      }
    }
  }

  void _filterPeople() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        _filteredPeople = _peopleWithMultipleMeasurements;
      } else {
        _filteredPeople = _peopleWithMultipleMeasurements
            .where((name) => name.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  List<MeasurementData> _getPersonMeasurements(String personName) {
    return _allMeasurementData
        .where((data) => data.personName.toLowerCase().trim() == personName.toLowerCase().trim())
        .toList()
      ..sort((a, b) => a.measurementDate.compareTo(b.measurementDate)); // Sort by date
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/Group 14.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: const BoxDecoration(
                  color: Color(0xFF1D3557),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'GROWTH CHART',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48), // Balance the back button
                  ],
                ),
              ),
              
              // Search Bar
              Container(
                padding: const EdgeInsets.all(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search by name...',
                      prefixIcon: Icon(
                        Icons.search,
                        color: Color(0xFF1D3557),
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF333333),
                    ),
                  ),
                ),
              ),
              
              // Content
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF1D3557),
                        ),
                      )
                    : _filteredPeople.isEmpty
                        ? _buildEmptyState()
                        : _buildGrowthChartsList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.show_chart,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No measurement yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Need at least 2 measurements to show growth chart',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildGrowthChartsList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _filteredPeople.length,
      itemBuilder: (context, index) {
        final personName = _filteredPeople[index];
        final measurements = _getPersonMeasurements(personName);
        
        return _buildPersonGrowthChart(personName, measurements);
      },
    );
  }

  Widget _buildPersonGrowthChart(String personName, List<MeasurementData> measurements) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header - Person Name (Dark Blue)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF1D3557),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Text(
              personName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          
          // Chart Area
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            child: _buildLineChart(measurements),
          ),
        ],
      ),
    );
  }

  Widget _buildLineChart(List<MeasurementData> measurements) {
    if (measurements.length < 2) {
      return const Center(
        child: Text(
          'Need at least 2 measurements to show growth',
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF666666),
          ),
        ),
      );
    }

    // Prepare chart data
    final spots = measurements.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.height);
    }).toList();

    // Calculate min and max values for Y-axis
    final heights = measurements.map((m) => m.height).toList();
    final minHeight = heights.reduce((a, b) => a < b ? a : b);
    final maxHeight = heights.reduce((a, b) => a > b ? a : b);
    final yAxisMin = (minHeight - 10).clamp(0, double.infinity);
    final yAxisMax = maxHeight + 10;

    return Column(
      children: [
        // Chart
        SizedBox(
          height: 250,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: true,
                horizontalInterval: 20,
                verticalInterval: 1,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Colors.grey.withOpacity(0.3),
                    strokeWidth: 1,
                  );
                },
                getDrawingVerticalLine: (value) {
                  return FlLine(
                    color: Colors.grey.withOpacity(0.3),
                    strokeWidth: 1,
                  );
                },
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: 1,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      if (value.toInt() < measurements.length) {
                        final date = measurements[value.toInt()].measurementDate;
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Text(
                            '${date.day}/${date.month}',
                            style: const TextStyle(
                              color: Color(0xFF666666),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        );
                      }
                      return const Text('');
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 20,
                    reservedSize: 40,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      return SideTitleWidget(
                        axisSide: meta.axisSide,
                        child: Text(
                          value.toInt().toString(),
                          style: const TextStyle(
                            color: Color(0xFF666666),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(
                show: true,
                border: Border.all(color: Colors.grey.withOpacity(0.3)),
              ),
              minX: 0,
              maxX: (measurements.length - 1).toDouble(),
              minY: yAxisMin?.toDouble(),
              maxY: yAxisMax?.toDouble(),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF457B9D),
                      Color(0xFF1D3557),
                    ],
                  ),
                  barWidth: 4,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, barData, index) {
                      return FlDotCirclePainter(
                        radius: 6,
                        color: const Color(0xFF1D3557),
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      );
                    },
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF457B9D).withOpacity(0.3),
                        const Color(0xFF1D3557).withOpacity(0.1),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
                             lineTouchData: LineTouchData(
                 enabled: true,
                 touchTooltipData: LineTouchTooltipData(
                   tooltipRoundedRadius: 8,
                   tooltipPadding: const EdgeInsets.all(8),
                  getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                    return touchedBarSpots.map((barSpot) {
                      final measurement = measurements[barSpot.x.toInt()];
                                             return LineTooltipItem(
                         '${measurement.height.toStringAsFixed(1)} cm\n${measurement.measurementDate.day}/${measurement.measurementDate.month}/${measurement.measurementDate.year}',
                         const TextStyle(
                           color: Colors.white,
                           fontWeight: FontWeight.bold,
                           fontSize: 12,
                         ),
                       );
                    }).toList();
                  },
                ),
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                color: Color(0xFF457B9D),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Height Growth',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1D3557),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
