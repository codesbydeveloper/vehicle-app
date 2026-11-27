import '../models/alert_item.dart';
import '../models/analysis_log.dart';
import '../models/dashboard_summary.dart';
import '../models/mission_status.dart';
import '../models/user_profile.dart';

class DummyData {
  DummyData._();

  static final dashboardSummary = DashboardSummary(
    assetHolding: const [
      AssetHoldingItem(categoryId: 'b_veh', label: 'B Veh', count: 16),
      AssetHoldingItem(categoryId: 'ee_mech', label: 'EE Mech', count: 14),
      AssetHoldingItem(categoryId: 'tcm', label: 'TCM', count: 8),
      AssetHoldingItem(categoryId: 'opto', label: 'Opto', count: 14),
      AssetHoldingItem(categoryId: 'nsc', label: 'NSC', count: 10),
      AssetHoldingItem(
        categoryId: 'small_arms',
        label: 'Small Arms',
        count: 12,
      ),
    ],
    missionStatus: const MissionStatus(fmc: 18, pmc: 5, nmc: 3),
    servicingDue: const ServicingDueSummary(
      title: 'Veh and Eqpt Servicing Due',
      total: 3,
      breakdown: [
        ServicingDueCategoryCount(categoryId: 'b_veh', label: 'B Veh', count: 1),
        ServicingDueCategoryCount(categoryId: 'ee_mech', label: 'EE Mech', count: 0),
        ServicingDueCategoryCount(categoryId: 'tcm', label: 'TCM', count: 0),
        ServicingDueCategoryCount(categoryId: 'opto', label: 'Opto', count: 0),
        ServicingDueCategoryCount(categoryId: 'nsc', label: 'NSC', count: 0),
        ServicingDueCategoryCount(
          categoryId: 'small_arms',
          label: 'Small Arms',
          count: 0,
        ),
        ServicingDueCategoryCount(categoryId: 'gun', label: 'Gun', count: 2),
      ],
      items: [
        ServicingDueItem(
          categoryId: 'b_veh',
          categoryLabel: 'B Veh',
          name: 'Maruti gypsy',
          regdNo: '11B 108331P',
          nextServiceDueDate: '2026-08-11',
          dueReasonLabel: 'Next service due date reached',
        ),
      ],
    ),
    statusDetails: [
      MissionStatusDetail(
        status: 'fmc',
        label: 'FMC 18',
        subtitle: 'Fully Mission Capable',
        count: 18,
        categories: _categoryCounts,
      ),
      MissionStatusDetail(
        status: 'pmc',
        label: 'PMC 05',
        subtitle: 'Partially Mission Capable',
        count: 5,
        categories: _categoryCounts,
      ),
      MissionStatusDetail(
        status: 'nmc',
        label: 'NMC 03',
        subtitle: 'Non Mission Capable',
        count: 3,
        categories: _categoryCounts,
      ),
    ],
  );

  static const _categoryCounts = [
    StatusCategoryCount(categoryId: 'b_veh', count: 5),
    StatusCategoryCount(categoryId: 'ee_mech', count: 5),
    StatusCategoryCount(categoryId: 'tcm', count: 5),
    StatusCategoryCount(categoryId: 'opto', count: 5),
    StatusCategoryCount(categoryId: 'nsc', count: 5),
    StatusCategoryCount(categoryId: 'small_arms', count: 5),
  ];

  static const analysisSummary = AnalysisSummary(
    total: 100,
    fmc: 60,
    pmc: 30,
    nmc: 10,
  );

  static final analysisGroups = [
    AnalysisDateGroup(
      date: DateTime(2026, 5, 24),
      logs: [
        AnalysisLogEntry(
          id: '1',
          title: 'Truck 02',
          logType: 'Vehicle Log',
          personnel: 'Maj Arun Kumar',
          detail1: 'XYZ STN -> ABC STN',
          detail2: 'KM: 12540-12680 (140 KM)',
          detail3: '',
          time: '10:30 AM',
          status: LogStatus.completed,
          imageUrl: '',
          date: DateTime(2026, 5, 24),
          category: 'B_VEH',
        ),
        AnalysisLogEntry(
          id: '2',
          title: 'Excavator 03',
          logType: 'EE Mech Log',
          personnel: 'Capt Rajesh',
          detail1: 'Usage: 5 Hrs 30 Mins',
          detail2: 'Engine Inspection',
          detail3: '',
          time: '09:15 AM',
          status: LogStatus.pending,
          imageUrl: '',
          date: DateTime(2026, 5, 24),
          category: 'EE_MECH',
        ),
      ],
    ),
    AnalysisDateGroup(
      date: DateTime(2026, 5, 23),
      logs: [
        AnalysisLogEntry(
          id: '3',
          title: 'Radio Set 01',
          logType: 'TCM Log',
          personnel: 'Lt Sharma',
          detail1: 'Maintenance Check',
          detail2: 'Parts: Antenna Cable',
          detail3: '',
          time: '02:45 PM',
          status: LogStatus.completed,
          imageUrl: '',
          date: DateTime(2026, 5, 23),
          category: 'TCM',
        ),
      ],
    ),
  ];

  static const grantOptionsEeMech = ['ACSFP', 'WE', 'OP WKS'];
  static const grantOptionsNsc = ['IT HARDWARE'];
  static const grantOptionsOpto = ['ACSFP', 'WE'];
  static const grantOptionsTcm = ['ACSFP', 'WE'];
  static const defectOptions = [
    'Engine Fault',
    'Electrical Issue',
    'Hydraulic Leak',
    'Brake System',
  ];
  static const ttrOptions = ['TTR-1', 'TTR-2', 'TTR-3', 'Routine', 'Emergency'];
  static const statusOptions = ['FMC', 'PMC', 'NMC', 'UNDER REPAIR'];
  static const vehicleOptions = [
    'TATA 2.5 TON',
    'TATA 2.5 TON/WB2KL',
    '5/7.5 TON ALS',
    '5/7.5 TON ALS/5KL WB',
    'Maruti gypsy',
    'Scorpio',
    'Jimny',
    'Safari 4x4 & 4x2',
    'LSV (Light Strike Vehicle)',
    'Motorcycle Hero Honda',
    'Motorcycle Royal Enfield',
    'Light Recovery Vehicle(LRV)',
    'Heavy Recovery Vehicle(HRV-AV-15)',
    'Bolero pickup',
    'Toyota fortuner',
    'ATV (All terrain Vehicle) (polaris)',
    'Force Gurkha',
    'Swift Dzire',
    'Innova',
    'Tata Xenon',
    'TATA SUMO AMB',
    'Swaraj Mazda AMB',
    'Maruti Ciaz',
    'M & M Rakshak',
  ];
  static const vehicleSystemOptions = [
    'Eng System',
    'Fuel system',
    'Transmission system',
    'Brake sys',
    'cooling sys',
    'Lubrication system',
    'MISC',
  ];
  static const eeMechSystemOptions = [
    'Eng system',
    'Fuel system',
    'Cooling system',
    'Lubrication system',
    'Electric system',
    'Misc',
  ];
  static const missionReliabilityOptions = [
    'Fully mission capable (FMC)',
    'Partially mission capable (PMC)',
    'Non mission capable (NMC)',
  ];
  static const vehStatusOptions = [
    'SER',
    'UNDER REPAIR',
    'BER',
    'CLASS-V',
    'VOR',
  ];
  static const eqptStatusOptions = [
    'SER',
    'UNDER REPAIR',
    'BER',
    'EOA',
  ];
  static const eqptStatusOptionsNsc = [
    'SER',
    'UNDER REPAIR',
    'BER',
  ];
  static const eqptStatusOptionsSmallArms = [
    'SER',
    'UNDER REPAIR',
    'EOA',
    'R4',
  ];
  static const eqptStatusOptionsGun = [
    'SER',
    'UNDER REPAIR',
    'EOA',
    'R4',
  ];
  static const systemOptions = [
    'Engine',
    'Transmission',
    'Electrical',
    'Hydraulic',
    'Brake System',
  ];
  static const gunTypeOptions = ['105mm IFG', '105mm LFG', '120mm MORTAR'];
  static const smallArmsNomenclatureOptions = [
    'Rifle 5.56mm INSAS (All type)',
    'Rifle 7.62mm AK-47 (All type)',
    'Rifle 7.62mm Galil Sniper (All type)',
    'Rifle 7.62mm AK-203',
    'Rifle 7.62mm SIG SAUER',
    'GM 5.56 mm INSAS LMG',
    'GM 7.62 mm MMG',
    'CM 9mm 2A/2A1',
    'Pistol Auto 9mm.',
    '9mm SMG MP-9',
    '40mm MGL',
    'GM 7.62 mm Negev LMG',
    '30mm AGL (AGS-30)',
    '14.5 / 20mm AMR',
    '51 mm Mortar.',
    '81 mm Mortar.',
    '84 mm RL Mk-III & IV',
    '8.6 x 70mm SAKO Sniper',
    '12 Bore Gun',
    'Rifle 5.56mm Tavor',
    'Rifle 7.62 mm PK',
    'GM 7.62 mm MGT',
    '12.7 mm HMG (.50")',
  ];

  static const userProfile = UserProfile(
    name: 'Maj Arun Kumar',
    rank: 'Major',
    unit: '621 EME BN — Red Horns Eagles',
    email: 'arun.kumar@eme.army.mil',
    phone: '+91 98765 43210',
    serviceNumber: 'IC-78421',
    role: 'Equipment Officer',
  );

  static final alerts = [
    const AlertItem(
      id: '1',
      title: 'Service Due — Truck 02',
      message: 'Next service due in 3 days. KM reading approaching limit.',
      type: AlertType.maintenance,
      priority: AlertPriority.high,
      time: '10 min ago',
      isRead: false,
      equipmentLabel: 'B Veh',
    ),
    const AlertItem(
      id: '2',
      title: 'NMC Status — Radio Set 01',
      message: 'Equipment marked Non Mission Capable. Immediate action required.',
      type: AlertType.mission,
      priority: AlertPriority.high,
      time: '1 hr ago',
      isRead: false,
      equipmentLabel: 'TCM',
    ),
    const AlertItem(
      id: '3',
      title: 'PME Scheduled',
      message: 'Quarterly preventive maintenance for EE Mech fleet on 12 Jul 2026.',
      type: AlertType.maintenance,
      priority: AlertPriority.medium,
      time: '3 hrs ago',
      isRead: true,
      equipmentLabel: 'EE Mech',
    ),
    const AlertItem(
      id: '4',
      title: 'Log Entry Pending',
      message: 'Small Arms log entry for INSAS Rifle pending approval.',
      type: AlertType.system,
      priority: AlertPriority.low,
      time: 'Yesterday',
      isRead: true,
      equipmentLabel: 'Small Arms',
    ),
    const AlertItem(
      id: '5',
      title: 'Critical Defect — Excavator 03',
      message: 'Hydraulic system failure reported. Workshop repair initiated.',
      type: AlertType.critical,
      priority: AlertPriority.high,
      time: 'Yesterday',
      isRead: false,
      equipmentLabel: 'EE Mech',
    ),
    const AlertItem(
      id: '6',
      title: 'Sync Complete',
      message: 'Offline logs synced successfully. 4 entries uploaded.',
      type: AlertType.system,
      priority: AlertPriority.low,
      time: '2 days ago',
      isRead: true,
      equipmentLabel: 'System',
    ),
  ];
}
