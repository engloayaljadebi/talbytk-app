import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class ProductRecords extends Table {
  TextColumn get id => text()();

  /// NULL identifies historical records with unknown ownership.
  TextColumn get ownerUserId => text().nullable()();

  TextColumn get supplierId => text()();

  TextColumn get supplierName => text()();

  TextColumn get name => text()();

  TextColumn get category => text().withDefault(const Constant(''))();

  TextColumn get brand => text().withDefault(const Constant(''))();

  TextColumn get description => text().withDefault(const Constant(''))();

  RealColumn get price => real()();

  IntColumn get quantity => integer().withDefault(const Constant(0))();

  BoolColumn get isAvailable => boolean().withDefault(const Constant(true))();

  RealColumn get discount => real().withDefault(const Constant(0))();

  RealColumn get rating => real().withDefault(const Constant(0))();

  TextColumn get colorsJson => text().withDefault(const Constant('[]'))();

  TextColumn get localImagePath => text().nullable()();

  TextColumn get remoteImageUrl => text().nullable()();

  /// Last optimistic-concurrency version confirmed by Laravel.
  IntColumn get serverVersion => integer().nullable()();

  TextColumn get syncStatus =>
      text().withDefault(const Constant('pendingCreate'))();

  TextColumn get syncError => text().nullable()();

  IntColumn get syncAttempts => integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  DateTimeColumn get deletedAt => dateTime().nullable()();

  /// Server product IDs may be cached separately for different accounts.
  /// Historical NULL-owner records are preserved but remain unclaimed.
  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerUserId, id},
  ];
}

/// Server-owned snapshot used only by customer Product Discovery.
///
/// This table is deliberately separate from ProductRecords because supplier
/// product management has independent pending/outbox semantics.
class ProductDiscoveryRecords extends Table {
  TextColumn get id => text()();

  TextColumn get supplierId => text()();

  TextColumn get supplierName => text()();

  /// Primary supplier location governorate returned by Laravel.
  TextColumn get supplierGovernorate => text().nullable()();

  TextColumn get name => text()();

  TextColumn get category => text().withDefault(const Constant(''))();

  TextColumn get brand => text().withDefault(const Constant(''))();

  TextColumn get description => text().withDefault(const Constant(''))();

  RealColumn get price => real()();

  IntColumn get quantity => integer().withDefault(const Constant(0))();

  BoolColumn get isAvailable => boolean().withDefault(const Constant(true))();

  RealColumn get discount => real().withDefault(const Constant(0))();

  RealColumn get rating => real().withDefault(const Constant(0))();

  TextColumn get colorsJson => text().withDefault(const Constant('[]'))();

  TextColumn get remoteImageUrl => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class OrderRecords extends Table {
  TextColumn get id => text()();

  /// Null is reserved for legacy records with unknown ownership.
  TextColumn get ownerUserId => text().nullable()();

  /// Server-issued reference, absent until the order is synchronized.
  TextColumn get orderNumber => text().nullable()();

  /// Business identity recorded when the order was submitted.
  TextColumn get buyerBusinessId => text().nullable()();

  /// Server-provided commercial name at submission time.
  TextColumn get buyerBusinessName => text().nullable()();

  TextColumn get status => text().withDefault(const Constant('pending'))();

  TextColumn get aggregateStatus =>
      text().withDefault(const Constant('pending_responses'))();

  TextColumn get notes => text().withDefault(const Constant(''))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class OrderItemRecords extends Table {
  TextColumn get id => text()();

  TextColumn get orderId =>
      text().references(OrderRecords, #id, onDelete: KeyAction.cascade)();

  TextColumn get productId => text().nullable()();

  TextColumn get supplierId => text().nullable()();

  TextColumn get supplierName => text().withDefault(const Constant(''))();

  TextColumn get productName => text()();

  RealColumn get unitPrice => real()();

  IntColumn get quantity => integer()();

  TextColumn get imageUrl => text().withDefault(const Constant(''))();

  /// 'catalog' for a product-backed item, 'manual' for a typed item.
  TextColumn get itemType => text().withDefault(const Constant('catalog'))();

  TextColumn get unit => text().nullable()();

  TextColumn get note => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A locally stored named cart.
///
/// NULL ownership is reserved for legacy carts whose owner
/// cannot be established safely during migration.
class CartRecords extends Table {
  TextColumn get id => text()();

  TextColumn get ownerUserId => text().nullable()();

  TextColumn get name => text()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One locally selected cart per authenticated account.
class CartActiveSelectionRecords extends Table {
  TextColumn get ownerUserId => text()();

  TextColumn get cartId =>
      text().references(CartRecords, #id, onDelete: KeyAction.cascade)();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {ownerUserId};
}

class CartItemRecords extends Table {
  TextColumn get id => text()();

  TextColumn get cartId =>
      text().references(CartRecords, #id, onDelete: KeyAction.cascade)();

  TextColumn get kind => text().withDefault(const Constant('catalog'))();

  TextColumn get productId => text().nullable()();

  TextColumn get supplierId => text().withDefault(const Constant(''))();

  TextColumn get supplierName => text().withDefault(const Constant(''))();

  TextColumn get productName => text()();

  RealColumn get price => real()();

  TextColumn get imageUrl => text().withDefault(const Constant(''))();

  TextColumn get localImagePath => text().nullable()();

  TextColumn get category => text().withDefault(const Constant(''))();

  TextColumn get brand => text().withDefault(const Constant(''))();

  BoolColumn get isAvailable => boolean().withDefault(const Constant(true))();

  TextColumn get description => text().withDefault(const Constant(''))();

  TextColumn get colorsJson => text().withDefault(const Constant('[]'))();

  IntColumn get productQuantity => integer().withDefault(const Constant(0))();

  RealColumn get discount => real().withDefault(const Constant(0))();

  RealColumn get rating => real().withDefault(const Constant(0))();

  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  TextColumn get syncError => text().nullable()();

  DateTimeColumn get productCreatedAt => dateTime().nullable()();

  DateTimeColumn get productUpdatedAt => dateTime().nullable()();

  IntColumn get cartQuantity => integer()();

  IntColumn get sortOrder => integer()();

  DateTimeColumn get updatedAt => dateTime()();

  TextColumn get unit => text().nullable()();

  TextColumn get note => text().nullable()();

  @override
  List<String> get customConstraints => [
    "CHECK (kind IN ('catalog', 'manual'))",
  ];

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// الحالات الأساسية لدورة حياة عملية الـOutbox.
///
/// هذه القيم تخص المزامنة فقط ولا تمثل الحالة التجارية للـOrder.

/// Durable identity for one logical online Product publication.
///
/// This is intentionally separate from SyncOperations:
/// Product Publishing is online-first and must never create a parallel
/// product:create Outbox mutation.
abstract final class ProductPublishAttemptStatuses {
  static const String pending = 'pending';
  static const String retrying = 'retrying';
  static const String permanentFailure = 'permanent_failure';
}

class ProductPublishAttemptRecords extends Table {
  TextColumn get idempotencyKey => text()();

  /// Temporary client-side identity of the logical publication.
  TextColumn get clientProductId => text()();

  /// NULL identifies historical attempts with unknown ownership.
  TextColumn get ownerUserId => text().nullable()();

  TextColumn get supplierId => text()();
  TextColumn get supplierName => text()();

  TextColumn get name => text()();
  TextColumn get category => text()();
  TextColumn get brand => text().withDefault(const Constant(''))();
  TextColumn get description => text().withDefault(const Constant(''))();

  RealColumn get price => real()();
  IntColumn get quantity => integer()();
  BoolColumn get isAvailable => boolean()();

  /// Persisted local image path is needed so a retry after process restart
  /// sends the same image content again.
  TextColumn get localImagePath => text().nullable()();

  TextColumn get status => text().withDefault(
    const Constant(ProductPublishAttemptStatuses.pending),
  )();

  IntColumn get attempts => integer().withDefault(const Constant(0))();

  TextColumn get lastError => text().nullable()();

  DateTimeColumn get nextAttemptAt => dateTime().nullable()();

  TextColumn get serverProductId => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {idempotencyKey};

  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerUserId, clientProductId},
  ];
}

abstract final class SyncOperationStatuses {
  static const String pending = 'pending';
  static const String retrying = 'retrying';
  static const String permanentFailure = 'permanent_failure';
}

class SyncOperations extends Table {
  TextColumn get id => text()();

  /// Null is reserved for legacy records with unknown ownership.
  TextColumn get ownerUserId => text().nullable()();

  TextColumn get entityType => text()();

  TextColumn get entityId => text()();

  TextColumn get operation => text()();

  TextColumn get payloadJson => text()();

  /// يحدد هل العملية تنتظر أول محاولة، تحتاج Retry، أو توقفت نهائيًا.
  ///
  /// permanentFailure لا يعني حذف البيانات؛ بل يمنع إعادة المحاولة التلقائية
  /// مع الاحتفاظ بالـpayload والخطأ للتحليل أو المعالجة اليدوية لاحقًا.
  TextColumn get status =>
      text().withDefault(const Constant(SyncOperationStatuses.pending))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();

  TextColumn get lastError => text().nullable()();

  DateTimeColumn get nextAttemptAt => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Server-owned notification snapshot isolated by authenticated user.
class NotificationRecords extends Table {
  TextColumn get userId => text()();

  TextColumn get id => text()();

  TextColumn get type => text()();

  TextColumn get title => text()();

  TextColumn get body => text()();

  TextColumn get dataJson => text().withDefault(const Constant('{}'))();

  BoolColumn get isRead => boolean().withDefault(const Constant(false))();

  DateTimeColumn get readAt => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {userId, id};
}

// -----------------------------------------------------------------------------
// Attendance / Kiosk local-first tables (Drift schema v18)
// ownerUserId is local account scope; it is not sent as a trusted server field.
// -----------------------------------------------------------------------------

abstract final class AttendanceSources {
  static const String mobile = 'mobile';
  static const String kiosk = 'kiosk';
  static const String manager = 'manager';
  static const String auto = 'auto';
}

abstract final class AttendanceApprovalStatuses {
  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';
}

class EmployeeWorkScheduleRecords extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();

  /// Local account scope. Never inferred from a membership row.
  TextColumn get ownerUserId => text().withLength(min: 1, max: 36)();

  TextColumn get businessMembershipId => text().withLength(min: 1, max: 36)();

  TextColumn get businessLocationId => text().withLength(min: 1, max: 36)();

  /// ISO weekday: 1 = Monday ... 7 = Sunday (matches Laravel).
  IntColumn get dayOfWeek => integer()();

  BoolColumn get isRestDay => boolean().withDefault(const Constant(false))();

  /// Local wall-clock time in HH:mm:ss format.
  TextColumn get startsAt => text().nullable()();
  TextColumn get endsAt => text().nullable()();

  /// 0 = ends on the same day; 1 = ends on the following day.
  IntColumn get endDayOffset => integer().withDefault(const Constant(0))();

  TextColumn get effectiveFrom => text().withLength(min: 10, max: 10)();
  TextColumn get effectiveTo => text().nullable()();

  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class AttendanceRecords extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();

  /// Local account scope for safe account switching and Outbox ownership.
  TextColumn get ownerUserId => text().withLength(min: 1, max: 36)();

  /// Set after the server accepts/reconciles this local record.
  TextColumn get serverAttendanceId => text().nullable()();

  TextColumn get businessMembershipId => text().withLength(min: 1, max: 36)();
  TextColumn get businessLocationId => text().withLength(min: 1, max: 36)();

  /// Immutable location timezone snapshot at the time of the punch.
  TextColumn get timezoneAtEvent => text().withLength(min: 1, max: 64)();
  TextColumn get workDate => text().withLength(min: 10, max: 10)();

  // Check-in: device time, server receipt time, and official server time.
  DateTimeColumn get checkInReportedAt => dateTime().nullable()();
  DateTimeColumn get checkInReceivedAt => dateTime().nullable()();
  DateTimeColumn get checkInAt => dateTime().nullable()();
  TextColumn get checkInSource => text().withLength(min: 1, max: 20)();
  BoolColumn get checkInTimeTrusted =>
      boolean().withDefault(const Constant(false))();
  TextColumn get checkInApprovalStatus => text()
      .withLength(min: 1, max: 20)
      .withDefault(const Constant(AttendanceApprovalStatuses.pending))();
  TextColumn get checkInApprovedByUserId => text().nullable()();
  DateTimeColumn get checkInApprovedAt => dateTime().nullable()();
  TextColumn get checkInApprovalReason => text().nullable()();

  // Check-out: all fields remain nullable until an actual check-out exists.
  DateTimeColumn get checkOutReportedAt => dateTime().nullable()();
  DateTimeColumn get checkOutReceivedAt => dateTime().nullable()();
  DateTimeColumn get checkOutAt => dateTime().nullable()();
  TextColumn get checkOutSource => text().nullable()();
  BoolColumn get checkOutTimeTrusted =>
      boolean().withDefault(const Constant(false))();
  TextColumn get checkOutApprovalStatus => text()
      .withLength(min: 1, max: 20)
      .withDefault(const Constant(AttendanceApprovalStatuses.pending))();
  TextColumn get checkOutApprovedByUserId => text().nullable()();
  DateTimeColumn get checkOutApprovedAt => dateTime().nullable()();
  TextColumn get checkOutApprovalReason => text().nullable()();

  TextColumn get recordedByUserId => text().nullable()();
  TextColumn get notes => text().nullable()();

  // Last server-side correction metadata (mirrors the Laravel record model).
  TextColumn get correctedByUserId => text().nullable()();
  TextColumn get correctionReason => text().nullable()();
  DateTimeColumn get correctedAt => dateTime().nullable()();

  /// Set when an offline grace-period rule requires central review.
  BoolColumn get requiresReview =>
      boolean().withDefault(const Constant(false))();

  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class AttendanceRestoreEvents extends Table {
  TextColumn get ownerUserId => text().withLength(min: 1, max: 36)();
  TextColumn get businessId => text().withLength(min: 1, max: 36)();
  TextColumn get serverEventId => text().withLength(min: 1, max: 36)();
  IntColumn get sequence => integer()();
  TextColumn get idempotencyKey => text().withLength(min: 1, max: 100)();
  TextColumn get clientAttendanceId => text().withLength(min: 1, max: 36)();
  TextColumn get businessMembershipId => text().withLength(min: 1, max: 36)();
  TextColumn get businessLocationId => text().withLength(min: 1, max: 36)();
  TextColumn get timezoneAtEvent => text().withLength(min: 1, max: 64)();
  TextColumn get workDate => text().withLength(min: 10, max: 10)();
  TextColumn get operation => text().withLength(min: 1, max: 16)();
  DateTimeColumn get reportedAt => dateTime()();
  TextColumn get source => text().withLength(min: 1, max: 20)();
  TextColumn get payloadSha256 => text().withLength(min: 64, max: 64)();
  IntColumn get acceptedVersion => integer()();
  DateTimeColumn get acceptedAt => dateTime()();
  TextColumn get serverAttendanceIdAtAccept => text().nullable()();
  TextColumn get attendanceRecordId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {ownerUserId, serverEventId};
}

class AttendanceRestoreProgressRecords extends Table {
  TextColumn get ownerUserId => text().withLength(min: 1, max: 36)();
  TextColumn get businessId => text().withLength(min: 1, max: 36)();
  TextColumn get status => text().withLength(min: 1, max: 24)();
  TextColumn get nextCursor => text().nullable()();
  IntColumn get pagesImported => integer().withDefault(const Constant(0))();
  IntColumn get eventsImported => integer().withDefault(const Constant(0))();
  IntColumn get pendingRecords => integer().withDefault(const Constant(0))();
  IntColumn get collisions => integer().withDefault(const Constant(0))();
  IntColumn get unsupportedLegacy => integer().withDefault(const Constant(0))();
  IntColumn get unlinkedEvents => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {ownerUserId, businessId};
}

class EmployeeLeaveRecords extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerUserId => text().withLength(min: 1, max: 36)();
  TextColumn get businessMembershipId => text().withLength(min: 1, max: 36)();
  TextColumn get type => text().withLength(min: 1, max: 30)();
  TextColumn get startsOn => text().withLength(min: 10, max: 10)();
  TextColumn get endsOn => text().withLength(min: 10, max: 10)();
  TextColumn get reason => text().nullable()();
  TextColumn get recordedByUserId => text().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class BusinessMembershipCacheRecords extends Table {
  TextColumn get ownerUserId => text().withLength(min: 1, max: 36)();
  TextColumn get businessMembershipId => text().withLength(min: 1, max: 36)();
  TextColumn get userId => text().withLength(min: 1, max: 36)();
  TextColumn get businessId => text().withLength(min: 1, max: 36)();

  /// No default: missing authorization data must remain unknown, not active.
  TextColumn get status => text().withLength(min: 1, max: 20)();
  TextColumn get roleCodesJson => text()();
  TextColumn get displayName => text().nullable()();
  TextColumn get username => text().nullable()();
  BoolColumn get pinEnrolled => boolean().withDefault(const Constant(false))();
  IntColumn get attendancePinVersion =>
      integer().withDefault(const Constant(0))();

  DateTimeColumn get joinedAt => dateTime()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get cacheExpiresAt => dateTime()();
  DateTimeColumn get lastSyncedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {ownerUserId, businessMembershipId};
}

class BusinessLocationCacheRecords extends Table {
  TextColumn get ownerUserId => text().withLength(min: 1, max: 36)();
  TextColumn get businessId => text().withLength(min: 1, max: 36)();
  TextColumn get locationId => text().withLength(min: 1, max: 36)();

  /// No default: an unknown timezone must block time-sensitive attendance.
  TextColumn get timezone => text().withLength(min: 1, max: 64)();
  TextColumn get name => text().withLength(min: 1, max: 100)();

  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get cacheExpiresAt => dateTime()();
  DateTimeColumn get lastSyncedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {ownerUserId, businessId};
}

class OrderRecipientRecords extends Table {
  TextColumn get orderId => text()();
  TextColumn get supplierId => text()();
  TextColumn get supplierName => text()();

  @override
  Set<Column<Object>> get primaryKey => {orderId, supplierId};
}

@DriftDatabase(
  tables: [
    ProductRecords,
    ProductPublishAttemptRecords,
    ProductDiscoveryRecords,
    OrderRecords,
    OrderItemRecords,
    CartRecords,
    CartActiveSelectionRecords,
    CartItemRecords,
    NotificationRecords,
    SyncOperations,
    EmployeeWorkScheduleRecords,
    AttendanceRecords,
    EmployeeLeaveRecords,
    BusinessMembershipCacheRecords,
    BusinessLocationCacheRecords,
    OrderRecipientRecords,
    AttendanceRestoreEvents,
    AttendanceRestoreProgressRecords,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'talbytk'));

  /// Test-only constructor that accepts an in-memory database executor.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 26;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        await _createSupplierDiscoveryCache();

        await customStatement('''
          CREATE UNIQUE INDEX cart_catalog_product_unique
          ON cart_item_records(cart_id, product_id)
          WHERE kind = 'catalog' AND product_id IS NOT NULL;
        ''');

        await customStatement('''
          CREATE INDEX cart_items_sort_index
          ON cart_item_records(cart_id, sort_order);
        ''');

        await _createAttendanceIndexesAndConstraints();
        await _createAttendanceRestoreEventIndexes();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.createTable(orderRecords);
          await m.createTable(orderItemRecords);
        }

        if (from < 3) {
          await m.createTable(productDiscoveryRecords);
        }

        if (from < 4) {
          await m.createTable(cartItemRecords);
        }
        if (from < 5) {
          // كل عمليات Outbox القديمة تعتبر pending افتراضيًا.
          // الإضافة Forward-Only وتحافظ على البيانات الموجودة بدون إعادة إنشاء الجدول.
          await m.addColumn(syncOperations, syncOperations.status);
        }
        if (from < 6) {
          await m.addColumn(orderRecords, orderRecords.aggregateStatus);
        }
        if (from < 7) {
          await m.createTable(notificationRecords);
        } else if (from < 8) {
          // Repair historical v7 databases that already report schema
          // version 7 but are missing NotificationRecords.
          final existingNotificationTables = await customSelect(
            "SELECT 1 FROM sqlite_master "
            "WHERE type = 'table' "
            "AND name = 'notification_records' "
            "LIMIT 1;",
          ).get();

          if (existingNotificationTables.isEmpty) {
            await m.createTable(notificationRecords);
          }
        }
        if (from < 9) {
          await _createSupplierDiscoveryCache();
        }

        /*
         * Historical v10:
         * persist the supplier governorate in the customer Product Discovery
         * snapshot without rebuilding or replacing that snapshot.
         */
        if (from < 10) {
          await _ensureProductDiscoveryGovernorateColumn(m);
        }

        /*
         * Historical v11:
         * durable online Product publication attempts.
         *
         * Governorate repair is deliberately repeated here so a development
         * database that temporarily reported v10 with the publish-attempt
         * table but without supplier_governorate is repaired forward-only.
         */
        if (from < 11) {
          await _ensureProductDiscoveryGovernorateColumn(m);
          await _ensureProductPublishAttemptTable(m);
        }

        if (from < 12) {
          await _ensureProductServerVersionColumn(m);
        }

        if (from < 13) {
          // Preserve legacy records without assigning an owner.
          await m.addColumn(orderRecords, orderRecords.ownerUserId);
          await m.addColumn(syncOperations, syncOperations.ownerUserId);
        }

        if (from < 14) {
          // Rebuild both tables to update identity constraints.
          // Historical rows retain NULL ownership.
          await m.alterTable(
            TableMigration(
              productRecords,
              newColumns: [productRecords.ownerUserId],
            ),
          );

          await m.alterTable(
            TableMigration(
              productPublishAttemptRecords,
              newColumns: [productPublishAttemptRecords.ownerUserId],
            ),
          );
        }

        if (from < 15 && to >= 15) {
          await _migrateCartTablesToV15(m);
        }
        if (from < 16 && to >= 16) {
          await _ensureCartActiveSelectionTable(m);
        }

        if (from < 17 && to >= 17) {
          await _migrateOrderItemsToV17(m);
        }

        if (from < 18 && to >= 18) {
          await _migrateToV18(m);
        }

        if (from < 19 && to >= 19) {
          await _migrateToV19();
        }

        if (from < 20 && to >= 20) {
          await _migrateToV20(m);
        }

        if (from < 21 && to >= 21) {
          await _migrateToV21(m);
        }

        if (from < 22 && to >= 22) {
          await m.createTable(orderRecipientRecords);
        }

        if (from < 23 && to >= 23) {
          await _migrateToV23();
        }

        if (from < 24 && to >= 24) {
          await m.createTable(attendanceRestoreEvents);
          await _createAttendanceRestoreEventIndexes();
        }

        if (from < 25 && to >= 25) {
          await m.createTable(attendanceRestoreProgressRecords);
        }

        if (from < 26 && to >= 26) {
          await customStatement(
            'DROP INDEX IF EXISTS attendance_membership_workdate_unique;',
          );
        }
      },
      beforeOpen: (details) async {
        if (!details.wasCreated && !details.hadUpgrade) {
          await transaction(() async {
            await _createAttendanceIndexesAndConstraints(
              validateExisting: true,
            );
          });
        }
      },
    );
  }

  /// Creates only the five v18 attendance tables. Existing v1-v17 tables and
  /// data are deliberately untouched. The existence checks make this step
  /// safe for development databases where a table may already have been added.
  Future<void> _migrateToV18(Migrator m) async {
    await transaction(() async {
      if (!await _tableExists('employee_work_schedule_records')) {
        await m.createTable(employeeWorkScheduleRecords);
      }
      if (!await _tableExists('attendance_records')) {
        await m.createTable(attendanceRecords);
      }
      if (!await _tableExists('employee_leave_records')) {
        await m.createTable(employeeLeaveRecords);
      }
      if (!await _tableExists('business_membership_cache_records')) {
        await m.createTable(businessMembershipCacheRecords);
      }
      if (!await _tableExists('business_location_cache_records')) {
        await m.createTable(businessLocationCacheRecords);
      }

      await _createAttendanceIndexesAndConstraints(validateExisting: true);
    });
  }

  Future<void> _migrateToV19() async {
    if (!await _tableExists('business_membership_cache_records')) {
      return;
    }

    final rows = await customSelect(
      "PRAGMA table_info('business_membership_cache_records');",
    ).get();
    final existingColumns = rows.map((r) => r.read<String>('name')).toSet();

    if (!existingColumns.contains('display_name')) {
      await customStatement(
        'ALTER TABLE business_membership_cache_records ADD COLUMN display_name TEXT;',
      );
    }
    if (!existingColumns.contains('username')) {
      await customStatement(
        'ALTER TABLE business_membership_cache_records ADD COLUMN username TEXT;',
      );
    }
    if (!existingColumns.contains('pin_enrolled')) {
      await customStatement(
        'ALTER TABLE business_membership_cache_records ADD COLUMN pin_enrolled INTEGER NOT NULL DEFAULT 0;',
      );
    }
    if (!existingColumns.contains('attendance_pin_version')) {
      await customStatement(
        'ALTER TABLE business_membership_cache_records ADD COLUMN attendance_pin_version INTEGER NOT NULL DEFAULT 0;',
      );
    }
  }

  Future<void> _migrateToV23() async {
    await transaction(() async {
      // Older local-first records were intentionally awaiting server review.
      // The v23 policy treats their recorded device time as immediately
      // approved locally while retaining the original reported evidence.
      await customStatement(
        'DROP TRIGGER IF EXISTS attendance_records_validate_update;',
      );
      await customStatement('''
        UPDATE attendance_records
        SET
          check_in_at = CASE
            WHEN check_in_approval_status = 'pending'
            THEN COALESCE(check_in_at, check_in_reported_at)
            ELSE check_in_at
          END,
          check_in_time_trusted = CASE
            WHEN check_in_approval_status = 'pending' THEN 1
            ELSE check_in_time_trusted
          END,
          check_in_approval_status = CASE
            WHEN check_in_approval_status = 'pending' THEN 'approved'
            ELSE check_in_approval_status
          END,
          check_in_approved_by_user_id = CASE
            WHEN check_in_approval_status = 'pending'
            THEN COALESCE(check_in_approved_by_user_id, recorded_by_user_id, owner_user_id)
            ELSE check_in_approved_by_user_id
          END,
          check_in_approved_at = CASE
            WHEN check_in_approval_status = 'pending'
            THEN COALESCE(check_in_approved_at, check_in_reported_at, check_in_received_at, created_at)
            ELSE check_in_approved_at
          END,
          check_out_at = CASE
            WHEN check_out_source IS NOT NULL AND check_out_approval_status = 'pending'
            THEN COALESCE(check_out_at, check_out_reported_at)
            ELSE check_out_at
          END,
          check_out_time_trusted = CASE
            WHEN check_out_source IS NOT NULL AND check_out_approval_status = 'pending' THEN 1
            ELSE check_out_time_trusted
          END,
          check_out_approval_status = CASE
            WHEN check_out_source IS NOT NULL AND check_out_approval_status = 'pending' THEN 'approved'
            ELSE check_out_approval_status
          END,
          check_out_approved_by_user_id = CASE
            WHEN check_out_source IS NOT NULL AND check_out_approval_status = 'pending'
            THEN COALESCE(check_out_approved_by_user_id, recorded_by_user_id, owner_user_id)
            ELSE check_out_approved_by_user_id
          END,
          check_out_approved_at = CASE
            WHEN check_out_source IS NOT NULL AND check_out_approval_status = 'pending'
            THEN COALESCE(check_out_approved_at, check_out_reported_at, check_out_received_at, updated_at)
            ELSE check_out_approved_at
          END,
          requires_review = 0
        WHERE check_in_approval_status = 'pending'
          OR (check_out_source IS NOT NULL AND check_out_approval_status = 'pending')
          OR requires_review = 1;
      ''');
      await _createAttendanceIndexesAndConstraints(validateExisting: true);
    });
  }

  /// Adds the official order reference without rebuilding existing orders.
  Future<void> _migrateToV21(Migrator m) async {
    final columns = await customSelect(
      "PRAGMA table_info('order_records');",
    ).get();

    if (columns.isEmpty) {
      throw StateError('Cannot migrate a missing order_records table.');
    }

    final existing = {for (final row in columns) row.read<String>('name'): row};

    for (final name in ['buyer_business_id', 'buyer_business_name']) {
      final column = existing[name];

      if (column == null) {
        continue;
      }

      final type = column.read<String>('type').toUpperCase();
      final notNull = column.read<int>('notnull');
      final primaryKey = column.read<int>('pk');

      if (type != 'TEXT' ||
          notNull != 0 ||
          primaryKey != 0 ||
          column.data['dflt_value'] != null) {
        throw StateError(
          'Incompatible existing order business identity column: $name',
        );
      }
    }

    if (!existing.containsKey('buyer_business_id')) {
      await m.addColumn(orderRecords, orderRecords.buyerBusinessId);
    }

    if (!existing.containsKey('buyer_business_name')) {
      await m.addColumn(orderRecords, orderRecords.buyerBusinessName);
    }
  }

  Future<void> _migrateToV20(Migrator m) async {
    final columns = await customSelect(
      "PRAGMA table_info('order_records');",
    ).get();

    if (columns.isEmpty) {
      throw StateError('Cannot migrate a missing order_records table.');
    }

    final existing = columns.where(
      (row) => row.read<String>('name') == 'order_number',
    );

    if (existing.isEmpty) {
      await m.addColumn(orderRecords, orderRecords.orderNumber);
      return;
    }

    final column = existing.single;

    if (column.read<String>('type').toUpperCase() != 'TEXT' ||
        column.read<int>('notnull') != 0 ||
        column.data['dflt_value'] != null) {
      throw StateError('Unexpected existing order_number column definition.');
    }
  }

  Future<bool> _tableExists(String tableName) async {
    final rows = await customSelect(
      "SELECT 1 FROM sqlite_master "
      "WHERE type = 'table' AND name = '$tableName' LIMIT 1;",
    ).get();
    return rows.isNotEmpty;
  }

  /// Shared by fresh installs and v17 -> v18 upgrades.
  /// These are local integrity constraints; Laravel remains the authority for
  /// membership, permissions, PIN verification, and final attendance approval.
  Future<void> _verifyV18AttendanceTableLayouts() async {
    const expectedPrimaryKeys = <String, Set<String>>{
      'employee_work_schedule_records': {'id'},
      'attendance_records': {'id'},
      'employee_leave_records': {'id'},
      'business_membership_cache_records': {
        'owner_user_id',
        'business_membership_id',
      },
      'business_location_cache_records': {'owner_user_id', 'business_id'},
    };

    for (final table in allTables) {
      final name = table.actualTableName;
      final expectedKey = expectedPrimaryKeys[name];

      if (expectedKey == null) continue;

      final rows = await customSelect("PRAGMA table_info('$name');").get();

      final actual = {for (final row in rows) row.read<String>('name'): row};

      final expected = table.$columns.map((column) => column.name).toSet();

      if (actual.length != expected.length ||
          !actual.keys.toSet().containsAll(expected)) {
        throw StateError('Incompatible v18 table layout: $name');
      }

      final actualKey = {
        for (final row in rows)
          if (row.read<int>('pk') > 0) row.read<String>('name'),
      };

      if (actualKey.length != expectedKey.length ||
          !actualKey.containsAll(expectedKey)) {
        throw StateError('Incompatible v18 primary key: $name');
      }

      for (final column in table.$columns) {
        final row = actual[column.name]!;
        final notNull = row.read<int>('notnull') == 1;

        if (notNull == column.$nullable) {
          throw StateError(
            'Incompatible v18 nullability: $name.${column.name}',
          );
        }
      }
    }

    final syncColumns = await customSelect(
      "PRAGMA table_info('sync_operations');",
    ).get();

    final syncNames = syncColumns
        .map((row) => row.read<String>('name'))
        .toSet();

    if (!syncNames.containsAll([
      'owner_user_id',
      'entity_type',
      'status',
      'created_at',
    ])) {
      throw StateError('Incompatible SyncOperations layout for v18');
    }
  }

  Future<void> _createAttendanceIndexesAndConstraints({
    bool validateExisting = false,
  }) async {
    await _verifyV18AttendanceTableLayouts();

    final statements = <String>[
      '''
      CREATE UNIQUE INDEX IF NOT EXISTS attendance_owner_server_id_unique
      ON attendance_records(owner_user_id, server_attendance_id)
      WHERE server_attendance_id IS NOT NULL;
      ''',
      '''
      CREATE INDEX IF NOT EXISTS attendance_owner_workdate_index
      ON attendance_records(owner_user_id, work_date);
      ''',
      '''
      CREATE INDEX IF NOT EXISTS attendance_owner_membership_index
      ON attendance_records(owner_user_id, business_membership_id);
      ''',
      '''
      CREATE UNIQUE INDEX IF NOT EXISTS employee_work_schedule_owner_membership_day_effective_unique
      ON employee_work_schedule_records(
        owner_user_id, business_membership_id, day_of_week, effective_from
      );
      ''',
      '''
      CREATE INDEX IF NOT EXISTS employee_work_schedule_owner_effective_index
      ON employee_work_schedule_records(
        owner_user_id, business_membership_id, effective_from, effective_to
      );
      ''',
      '''
      CREATE INDEX IF NOT EXISTS employee_leave_owner_membership_dates_index
      ON employee_leave_records(
        owner_user_id, business_membership_id, starts_on, ends_on
      );
      ''',
      '''
      CREATE INDEX IF NOT EXISTS business_membership_cache_owner_business_index
      ON business_membership_cache_records(owner_user_id, business_id);
      ''',
      '''
      CREATE INDEX IF NOT EXISTS business_membership_cache_owner_user_index
      ON business_membership_cache_records(owner_user_id, user_id);
      ''',
      '''
      CREATE INDEX IF NOT EXISTS business_location_cache_owner_index
      ON business_location_cache_records(owner_user_id, business_id);
      ''',
      '''
      CREATE INDEX IF NOT EXISTS sync_operations_attendance_owner_status_created_index
      ON sync_operations(owner_user_id, entity_type, status, created_at);
      ''',

      // Schedule validation on INSERT and UPDATE.
      '''
      CREATE TRIGGER IF NOT EXISTS employee_work_schedule_validate_insert
      BEFORE INSERT ON employee_work_schedule_records
      WHEN NEW.day_of_week NOT BETWEEN 1 AND 7
        OR NEW.end_day_offset NOT IN (0, 1)
        OR (NEW.effective_to IS NOT NULL AND NEW.effective_to < NEW.effective_from)
        OR (NEW.is_rest_day = 1 AND (NEW.starts_at IS NOT NULL OR NEW.ends_at IS NOT NULL OR NEW.end_day_offset <> 0))
        OR (NEW.is_rest_day = 0 AND (NEW.starts_at IS NULL OR NEW.ends_at IS NULL))
        OR (NEW.is_rest_day = 0 AND NEW.end_day_offset = 0 AND NEW.starts_at >= NEW.ends_at)
        OR (NEW.is_rest_day = 0 AND NEW.end_day_offset = 1 AND NEW.ends_at > NEW.starts_at)
      BEGIN
        SELECT RAISE(ABORT, 'Invalid employee work schedule');
      END;
      ''',
      '''
      CREATE TRIGGER IF NOT EXISTS employee_work_schedule_validate_update
      BEFORE UPDATE ON employee_work_schedule_records
      WHEN NEW.day_of_week NOT BETWEEN 1 AND 7
        OR NEW.end_day_offset NOT IN (0, 1)
        OR (NEW.effective_to IS NOT NULL AND NEW.effective_to < NEW.effective_from)
        OR (NEW.is_rest_day = 1 AND (NEW.starts_at IS NOT NULL OR NEW.ends_at IS NOT NULL OR NEW.end_day_offset <> 0))
        OR (NEW.is_rest_day = 0 AND (NEW.starts_at IS NULL OR NEW.ends_at IS NULL))
        OR (NEW.is_rest_day = 0 AND NEW.end_day_offset = 0 AND NEW.starts_at >= NEW.ends_at)
        OR (NEW.is_rest_day = 0 AND NEW.end_day_offset = 1 AND NEW.ends_at > NEW.starts_at)
      BEGIN
        SELECT RAISE(ABORT, 'Invalid employee work schedule');
      END;
      ''',
      // Date-range overlap must handle NULL effective_to as an open-ended range.
      '''
      CREATE TRIGGER IF NOT EXISTS employee_work_schedule_no_overlap_insert
      BEFORE INSERT ON employee_work_schedule_records
      WHEN EXISTS (
        SELECT 1
        FROM employee_work_schedule_records AS existing
        WHERE existing.owner_user_id = NEW.owner_user_id
          AND existing.business_membership_id = NEW.business_membership_id
          AND existing.day_of_week = NEW.day_of_week
          AND (existing.effective_to IS NULL OR NEW.effective_from <= existing.effective_to)
          AND (NEW.effective_to IS NULL OR existing.effective_from <= NEW.effective_to)
      )
      BEGIN
        SELECT RAISE(ABORT, 'Overlapping employee work schedule');
      END;
      ''',
      '''
      CREATE TRIGGER IF NOT EXISTS employee_work_schedule_no_overlap_update
      BEFORE UPDATE ON employee_work_schedule_records
      WHEN EXISTS (
        SELECT 1
        FROM employee_work_schedule_records AS existing
        WHERE existing.owner_user_id = NEW.owner_user_id
          AND existing.business_membership_id = NEW.business_membership_id
          AND existing.day_of_week = NEW.day_of_week
          AND existing.id <> NEW.id
          AND (existing.effective_to IS NULL OR NEW.effective_from <= existing.effective_to)
          AND (NEW.effective_to IS NULL OR existing.effective_from <= NEW.effective_to)
      )
      BEGIN
        SELECT RAISE(ABORT, 'Overlapping employee work schedule');
      END;
      ''',

      // Attendance validation: trust is independent from manager approval.
      '''
      CREATE TRIGGER IF NOT EXISTS attendance_records_validate_insert
      BEFORE INSERT ON attendance_records
      WHEN NEW.check_in_source NOT IN ('mobile', 'kiosk', 'manager', 'auto')
        OR (NEW.check_in_reported_at IS NULL AND NEW.check_in_at IS NULL)
        OR NEW.check_in_approval_status NOT IN ('pending', 'approved', 'rejected')
        OR NEW.check_out_approval_status NOT IN ('pending', 'approved', 'rejected')
        OR (NEW.check_in_approval_status = 'pending' AND (NEW.check_in_approved_by_user_id IS NOT NULL OR NEW.check_in_approved_at IS NOT NULL OR NEW.check_in_approval_reason IS NOT NULL))
        OR (NEW.check_in_approval_status IN ('approved', 'rejected') AND (NEW.check_in_approved_by_user_id IS NULL OR length(trim(NEW.check_in_approved_by_user_id, char(9) || char(10) || char(13) || ' ')) = 0 OR NEW.check_in_approved_at IS NULL))
        OR (NEW.check_in_approval_status = 'rejected' AND (NEW.check_in_approval_reason IS NULL OR length(trim(NEW.check_in_approval_reason, char(9) || char(10) || char(13) || ' ')) = 0))
        OR (NEW.check_out_approval_status = 'pending' AND (NEW.check_out_approved_by_user_id IS NOT NULL OR NEW.check_out_approved_at IS NOT NULL OR NEW.check_out_approval_reason IS NOT NULL))
        OR (NEW.check_out_approval_status IN ('approved', 'rejected') AND (NEW.check_out_approved_by_user_id IS NULL OR length(trim(NEW.check_out_approved_by_user_id, char(9) || char(10) || char(13) || ' ')) = 0 OR NEW.check_out_approved_at IS NULL))
        OR (NEW.check_out_approval_status = 'rejected' AND (NEW.check_out_approval_reason IS NULL OR length(trim(NEW.check_out_approval_reason, char(9) || char(10) || char(13) || ' ')) = 0))
        OR (NEW.check_out_approval_status IN ('approved', 'rejected') AND NEW.check_out_source IS NULL)
        OR (NEW.check_out_source IS NOT NULL AND NEW.check_out_source NOT IN ('mobile', 'kiosk', 'manager', 'auto'))
        OR (NEW.check_out_source IS NOT NULL AND NEW.check_out_reported_at IS NULL AND NEW.check_out_received_at IS NULL AND NEW.check_out_at IS NULL)
        OR (NEW.check_in_time_trusted = 1 AND NEW.check_in_at IS NULL)
        OR (NEW.check_out_time_trusted = 1 AND NEW.check_out_at IS NULL)
        OR ((NEW.check_out_reported_at IS NOT NULL OR NEW.check_out_received_at IS NOT NULL OR NEW.check_out_at IS NOT NULL)
            AND (NEW.check_out_source IS NULL OR COALESCE(NEW.check_in_reported_at, NEW.check_in_at) IS NULL))
        OR (NEW.check_out_reported_at IS NOT NULL AND NEW.check_in_reported_at IS NOT NULL
            AND NEW.check_out_reported_at <= NEW.check_in_reported_at)
        OR (NEW.check_out_at IS NOT NULL AND NEW.check_in_at IS NOT NULL
            AND NEW.check_out_at <= NEW.check_in_at)
        OR (NEW.corrected_by_user_id IS NULL AND NEW.correction_reason IS NOT NULL)
        OR (NEW.corrected_by_user_id IS NOT NULL AND
            (NEW.correction_reason IS NULL OR length(trim(NEW.correction_reason)) = 0 OR NEW.corrected_at IS NULL))
        OR (NEW.corrected_by_user_id IS NULL AND NEW.corrected_at IS NOT NULL)
      BEGIN
        SELECT RAISE(ABORT, 'Invalid attendance record');
      END;
      ''',
      '''
      CREATE TRIGGER IF NOT EXISTS attendance_records_validate_update
      BEFORE UPDATE ON attendance_records
      WHEN NEW.check_in_source NOT IN ('mobile', 'kiosk', 'manager', 'auto')
        OR (NEW.check_in_reported_at IS NULL AND NEW.check_in_at IS NULL)
        OR NEW.check_in_approval_status NOT IN ('pending', 'approved', 'rejected')
        OR NEW.check_out_approval_status NOT IN ('pending', 'approved', 'rejected')
        OR (NEW.check_in_approval_status = 'pending' AND (NEW.check_in_approved_by_user_id IS NOT NULL OR NEW.check_in_approved_at IS NOT NULL OR NEW.check_in_approval_reason IS NOT NULL))
        OR (NEW.check_in_approval_status IN ('approved', 'rejected') AND (NEW.check_in_approved_by_user_id IS NULL OR length(trim(NEW.check_in_approved_by_user_id, char(9) || char(10) || char(13) || ' ')) = 0 OR NEW.check_in_approved_at IS NULL))
        OR (NEW.check_in_approval_status = 'rejected' AND (NEW.check_in_approval_reason IS NULL OR length(trim(NEW.check_in_approval_reason, char(9) || char(10) || char(13) || ' ')) = 0))
        OR (NEW.check_out_approval_status = 'pending' AND (NEW.check_out_approved_by_user_id IS NOT NULL OR NEW.check_out_approved_at IS NOT NULL OR NEW.check_out_approval_reason IS NOT NULL))
        OR (NEW.check_out_approval_status IN ('approved', 'rejected') AND (NEW.check_out_approved_by_user_id IS NULL OR length(trim(NEW.check_out_approved_by_user_id, char(9) || char(10) || char(13) || ' ')) = 0 OR NEW.check_out_approved_at IS NULL))
        OR (NEW.check_out_approval_status = 'rejected' AND (NEW.check_out_approval_reason IS NULL OR length(trim(NEW.check_out_approval_reason, char(9) || char(10) || char(13) || ' ')) = 0))
        OR (NEW.check_out_approval_status IN ('approved', 'rejected') AND NEW.check_out_source IS NULL)
        OR (NEW.check_out_source IS NOT NULL AND NEW.check_out_source NOT IN ('mobile', 'kiosk', 'manager', 'auto'))
        OR (NEW.check_out_source IS NOT NULL AND NEW.check_out_reported_at IS NULL AND NEW.check_out_received_at IS NULL AND NEW.check_out_at IS NULL)
        OR (NEW.check_in_time_trusted = 1 AND NEW.check_in_at IS NULL)
        OR (NEW.check_out_time_trusted = 1 AND NEW.check_out_at IS NULL)
        OR ((NEW.check_out_reported_at IS NOT NULL OR NEW.check_out_received_at IS NOT NULL OR NEW.check_out_at IS NOT NULL)
            AND (NEW.check_out_source IS NULL OR COALESCE(NEW.check_in_reported_at, NEW.check_in_at) IS NULL))
        OR (NEW.check_out_reported_at IS NOT NULL AND NEW.check_in_reported_at IS NOT NULL
            AND NEW.check_out_reported_at <= NEW.check_in_reported_at)
        OR (NEW.check_out_at IS NOT NULL AND NEW.check_in_at IS NOT NULL
            AND NEW.check_out_at <= NEW.check_in_at)
        OR (NEW.corrected_by_user_id IS NULL AND NEW.correction_reason IS NOT NULL)
        OR (NEW.corrected_by_user_id IS NOT NULL AND
            (NEW.correction_reason IS NULL OR length(trim(NEW.correction_reason)) = 0 OR NEW.corrected_at IS NULL))
        OR (NEW.corrected_by_user_id IS NULL AND NEW.corrected_at IS NOT NULL)
      BEGIN
        SELECT RAISE(ABORT, 'Invalid attendance record');
      END;
      ''',

      // Preserve original attendance evidence during reconciliation.
      '''
      CREATE TRIGGER IF NOT EXISTS attendance_records_immutable_update
      BEFORE UPDATE ON attendance_records
      WHEN NEW.work_date IS NOT OLD.work_date
        OR NEW.timezone_at_event IS NOT OLD.timezone_at_event
        OR NEW.check_in_source IS NOT OLD.check_in_source
        OR (OLD.check_in_reported_at IS NOT NULL
            AND NEW.check_in_reported_at IS NOT OLD.check_in_reported_at)
        OR (OLD.check_out_reported_at IS NOT NULL
            AND NEW.check_out_reported_at IS NOT OLD.check_out_reported_at)
        OR (OLD.check_out_source IS NOT NULL
            AND NEW.check_out_source IS NOT OLD.check_out_source)
        OR (OLD.check_in_received_at IS NOT NULL
            AND NEW.check_in_received_at IS NOT OLD.check_in_received_at)
        OR (OLD.check_out_received_at IS NOT NULL
            AND NEW.check_out_received_at IS NOT OLD.check_out_received_at)
      BEGIN
        SELECT RAISE(ABORT, 'Original attendance evidence is immutable');
      END;
      ''',
      // Existing official timestamps require a new documented correction.
      '''
      CREATE TRIGGER IF NOT EXISTS attendance_records_official_correction_update
      BEFORE UPDATE ON attendance_records
      WHEN (
          (OLD.check_in_at IS NOT NULL
            AND NEW.check_in_at IS NOT OLD.check_in_at)
          OR
          (OLD.check_out_at IS NOT NULL
            AND NEW.check_out_at IS NOT OLD.check_out_at)
        )
        AND (
          (OLD.check_in_at IS NOT NULL AND NEW.check_in_at IS NULL)
          OR (OLD.check_out_at IS NOT NULL AND NEW.check_out_at IS NULL)
          OR NEW.corrected_by_user_id IS NULL
          OR length(trim(NEW.corrected_by_user_id, char(9) || char(10) || char(13) || ' ')) = 0
          OR NEW.correction_reason IS NULL
          OR length(trim(NEW.correction_reason, char(9) || char(10) || char(13) || ' ')) = 0
          OR NEW.corrected_at IS NULL
          OR (OLD.corrected_at IS NOT NULL
              AND NEW.corrected_at <= OLD.corrected_at)
        )
      BEGIN
        SELECT RAISE(ABORT, 'Official attendance change requires a fresh correction');
      END;
      ''',

      // Leave date range and supported type validation.
      '''
      CREATE TRIGGER IF NOT EXISTS employee_leave_validate_insert
      BEFORE INSERT ON employee_leave_records
      WHEN NEW.starts_on > NEW.ends_on
        OR NEW.type NOT IN ('annual', 'sick', 'unpaid', 'other')
      BEGIN
        SELECT RAISE(ABORT, 'Invalid employee leave');
      END;
      ''',
      '''
      CREATE TRIGGER IF NOT EXISTS employee_leave_validate_update
      BEFORE UPDATE ON employee_leave_records
      WHEN NEW.starts_on > NEW.ends_on
        OR NEW.type NOT IN ('annual', 'sick', 'unpaid', 'other')
      BEGIN
        SELECT RAISE(ABORT, 'Invalid employee leave');
      END;
      ''',

      // Legacy SyncOperations rows may keep NULL owners; new attendance rows may not.
      '''
      CREATE TRIGGER IF NOT EXISTS sync_operations_attendance_owner_insert
      BEFORE INSERT ON sync_operations
      WHEN NEW.entity_type = 'attendance' AND NEW.owner_user_id IS NULL
      BEGIN
        SELECT RAISE(ABORT, 'Attendance SyncOperation requires ownerUserId');
      END;
      ''',
      '''
      CREATE TRIGGER IF NOT EXISTS sync_operations_attendance_owner_update
      BEFORE UPDATE ON sync_operations
      WHEN NEW.entity_type = 'attendance' AND NEW.owner_user_id IS NULL
      BEGIN
        SELECT RAISE(ABORT, 'Attendance SyncOperation requires ownerUserId');
      END;
      ''',
    ];

    String normalizeSql(String sql) {
      return sql
          .trim()
          .replaceFirst(
            RegExp(r'\s+IF\s+NOT\s+EXISTS\s+', caseSensitive: false),
            ' ',
          )
          .replaceFirst(RegExp(r';\s*$'), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
    }

    final existing = await customSelect(
      "SELECT type, name, tbl_name, sql FROM sqlite_master "
      "WHERE type IN ('index', 'trigger') AND sql IS NOT NULL;",
    ).get();

    final byName = {for (final row in existing) row.read<String>('name'): row};

    var changed = false;

    final header = RegExp(
      r'^\s*CREATE\s+(?:UNIQUE\s+)?(INDEX|TRIGGER)'
      r'\s+IF\s+NOT\s+EXISTS\s+([a-z_][a-z_0-9]*)\b',
      caseSensitive: false,
    );

    for (final statement in statements) {
      final match = header.firstMatch(statement);

      if (match == null) {
        throw StateError('Unexpected v18 constraint statement');
      }

      final type = match.group(1)!.toLowerCase();
      final name = match.group(2)!;

      final target = RegExp(
        r'\bON\s+([a-z_][a-z_0-9]*)\b',
        caseSensitive: false,
      ).firstMatch(statement);

      if (target == null) {
        throw StateError('Missing v18 constraint target: $name');
      }

      final old = byName[name];

      if (old != null) {
        if (old.read<String>('type') != type ||
            old.read<String>('tbl_name') != target.group(1)) {
          throw StateError('Unexpected schema object collision: $name');
        }

        if (normalizeSql(old.read<String>('sql')) == normalizeSql(statement)) {
          continue;
        }

        await customStatement('DROP ${type.toUpperCase()} "$name";');
      }

      await customStatement(statement);
      changed = true;
    }

    if (validateExisting && changed) {
      // Exercise validation triggers against existing attendance rows.
      // The savepoint ensures the probes never persist row updates.
      await customStatement('SAVEPOINT talbytk_v18_validate;');

      try {
        for (final table in const [
          'employee_work_schedule_records',
          'attendance_records',
          'employee_leave_records',
        ]) {
          await customStatement('UPDATE "$table" SET id = id;');
        }

        await customStatement(
          "UPDATE sync_operations "
          "SET owner_user_id = owner_user_id "
          "WHERE entity_type = 'attendance';",
        );
      } finally {
        await customStatement('ROLLBACK TO SAVEPOINT talbytk_v18_validate;');
        await customStatement('RELEASE SAVEPOINT talbytk_v18_validate;');
      }
    }
  }

  Future<void> _createAttendanceRestoreEventIndexes() async {
    await customStatement('''
      CREATE UNIQUE INDEX IF NOT EXISTS attendance_restore_event_owner_business_sequence_unique
      ON attendance_restore_events(owner_user_id, business_id, sequence);
    ''');
    await customStatement('''
      CREATE UNIQUE INDEX IF NOT EXISTS attendance_restore_event_owner_business_key_unique
      ON attendance_restore_events(owner_user_id, business_id, idempotency_key);
    ''');
    await customStatement('''
      CREATE INDEX IF NOT EXISTS attendance_restore_event_owner_date_index
      ON attendance_restore_events(owner_user_id, business_id, work_date, sequence);
    ''');
  }

  /// Rebuilds order_item_records for the v17 manual-item shape.
  ///
  /// product_id and supplier_id become nullable so a manual item can be stored
  /// without a catalog product or supplier. Existing rows keep their data and
  /// receive item_type = 'catalog'.
  Future<void> _migrateOrderItemsToV17(Migrator m) async {
    final existing = await customSelect(
      "SELECT 1 FROM sqlite_master "
      "WHERE type = 'table' "
      "AND name = 'order_item_records' "
      "LIMIT 1;",
    ).get();

    if (existing.isEmpty) {
      // Historical fixtures may lack the table; create it in the v17 shape.
      await m.createTable(orderItemRecords);
      return;
    }

    await m.alterTable(
      TableMigration(
        orderItemRecords,
        newColumns: [
          orderItemRecords.itemType,
          orderItemRecords.unit,
          orderItemRecords.note,
        ],
      ),
    );
  }

  /// Converts the legacy single cart into the v15 multi-cart schema.
  /// Existing orders and sync operations are not modified.
  /// Creates the active-cart selection table when upgrading to v16.
  /// Handles historical test fixtures that already have this table.
  Future<void> _ensureCartActiveSelectionTable(Migrator m) async {
    final existing = await customSelect(
      "SELECT 1 FROM sqlite_master "
      "WHERE type = 'table' "
      "AND name = 'cart_active_selection_records' "
      "LIMIT 1;",
    ).get();

    if (existing.isEmpty) {
      await m.createTable(cartActiveSelectionRecords);
    }
  }

  Future<void> _migrateCartTablesToV15(Migrator m) async {
    final existingTables = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name IN ('cart_records', 'cart_item_records');",
    ).get();

    final names = existingTables.map((row) => row.read<String>('name')).toSet();

    final hasCarts = names.contains('cart_records');
    final hasItems = names.contains('cart_item_records');

    if (hasItems) {
      final columns = await customSelect(
        "PRAGMA table_info('cart_item_records');",
      ).get();

      final columnNames = columns
          .map((row) => row.read<String>('name'))
          .toSet();

      final isV15 = columnNames.containsAll({
        'id',
        'cart_id',
        'kind',
        'product_id',
        'unit',
        'note',
      });

      if (isV15) {
        if (!hasCarts) {
          final count = await customSelect(
            'SELECT COUNT(*) AS item_count FROM cart_item_records;',
          ).getSingle();

          if (count.read<int>('item_count') != 0) {
            throw StateError(
              'V15 cart items exist without their parent cart table.',
            );
          }

          await m.createTable(cartRecords);
        }

        await _ensureV15CartIndexes();
        return;
      }

      if (!columnNames.contains('product_id') ||
          columnNames.contains('cart_id')) {
        throw StateError('Unsupported historical cart schema.');
      }
    } else {
      if (!hasCarts) {
        await m.createTable(cartRecords);
      }

      await m.createTable(cartItemRecords);
      await _ensureV15CartIndexes();
      return;
    }

    if (hasCarts) {
      throw StateError('Unexpected cart_records table with legacy cart items.');
    }
    await customStatement('''
      CREATE TABLE cart_records (
        id TEXT NOT NULL PRIMARY KEY,
        owner_user_id TEXT,
        name TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
    ''');

    // Unknown legacy ownership must remain unclaimed.
    // Create the historical cart only when legacy items exist.
    await customStatement('''
      INSERT INTO cart_records (
        id, owner_user_id, name, created_at, updated_at
      )
      SELECT
        'legacy-v14-unclaimed',
        NULL,
        'السلة السابقة',
        MIN(updated_at),
        MAX(updated_at)
      FROM cart_item_records
      HAVING COUNT(*) > 0;
    ''');

    await customStatement('''
      CREATE TABLE cart_item_records_v15 (
        id TEXT NOT NULL PRIMARY KEY,
        cart_id TEXT NOT NULL REFERENCES cart_records(id)
          ON DELETE CASCADE,
        kind TEXT NOT NULL DEFAULT 'catalog',
        product_id TEXT,
        supplier_id TEXT NOT NULL DEFAULT '',
        supplier_name TEXT NOT NULL DEFAULT '',
        product_name TEXT NOT NULL,
        price REAL NOT NULL,
        image_url TEXT NOT NULL DEFAULT '',
        local_image_path TEXT,
        category TEXT NOT NULL DEFAULT '',
        brand TEXT NOT NULL DEFAULT '',
        is_available INTEGER NOT NULL DEFAULT 1,
        description TEXT NOT NULL DEFAULT '',
        colors_json TEXT NOT NULL DEFAULT '[]',
        product_quantity INTEGER NOT NULL DEFAULT 0,
        discount REAL NOT NULL DEFAULT 0,
        rating REAL NOT NULL DEFAULT 0,
        sync_status TEXT NOT NULL DEFAULT 'synced',
        sync_error TEXT,
        product_created_at INTEGER,
        product_updated_at INTEGER,
        cart_quantity INTEGER NOT NULL,
        sort_order INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        unit TEXT,
        note TEXT,
        CHECK (kind IN ('catalog', 'manual'))
      );
    ''');

    // Preserve every existing column and its stored value.
    await customStatement('''
      INSERT INTO cart_item_records_v15 (
        id, cart_id, kind, product_id,
        supplier_id, supplier_name, product_name,
        price, image_url, local_image_path,
        category, brand, is_available, description,
        colors_json, product_quantity, discount,
        rating, sync_status, sync_error,
        product_created_at, product_updated_at,
        cart_quantity, sort_order, updated_at
      )
      SELECT
        'legacy-catalog:' || product_id,
        'legacy-v14-unclaimed',
        'catalog',
        product_id,
        supplier_id, supplier_name, product_name,
        price, image_url, local_image_path,
        category, brand, is_available, description,
        colors_json, product_quantity, discount,
        rating, sync_status, sync_error,
        product_created_at, product_updated_at,
        cart_quantity, sort_order, updated_at
      FROM cart_item_records;
    ''');

    await customStatement('DROP TABLE cart_item_records;');

    await customStatement('''
      ALTER TABLE cart_item_records_v15
      RENAME TO cart_item_records;
    ''');

    await customStatement('''
      CREATE UNIQUE INDEX cart_catalog_product_unique
      ON cart_item_records(cart_id, product_id)
      WHERE kind = 'catalog' AND product_id IS NOT NULL;
    ''');

    await customStatement('''
      CREATE INDEX cart_items_sort_index
      ON cart_item_records(cart_id, sort_order);
    ''');
  }

  Future<void> _ensureV15CartIndexes() async {
    await customStatement('''
      CREATE UNIQUE INDEX IF NOT EXISTS cart_catalog_product_unique
      ON cart_item_records(cart_id, product_id)
      WHERE kind = 'catalog' AND product_id IS NOT NULL;
    ''');

    await customStatement('''
      CREATE INDEX IF NOT EXISTS cart_items_sort_index
      ON cart_item_records(cart_id, sort_order);
    ''');
  }

  Future<void> _ensureProductServerVersionColumn(Migrator m) async {
    /*
     * Historical databases and migration fixtures may legitimately predate
     * ProductRecords entirely. Never issue ALTER TABLE against a missing table.
     */
    final existingTables = await customSelect(
      "SELECT 1 FROM sqlite_master "
      "WHERE type = 'table' "
      "AND name = 'product_records' "
      "LIMIT 1;",
    ).get();

    if (existingTables.isEmpty) {
      await m.createTable(productRecords);

      return;
    }

    /*
     * Forward-only and restart-safe: transitional databases may already contain
     * the v12 column even while reporting an older user_version.
     */
    final columns = await customSelect(
      "PRAGMA table_info('product_records');",
    ).get();

    final hasServerVersion = columns.any(
      (row) => row.data['name'] == 'server_version',
    );

    if (!hasServerVersion) {
      await m.addColumn(productRecords, productRecords.serverVersion);
    }

    /*
     * Laravel introduced Product.version with default 1 in this rollout.
     * Only rows representing products that already exist on the server receive
     * that baseline. A local pending create has no server concurrency token.
     *
     * If the real server has already advanced beyond 1, the first mutation is
     * rejected with HTTP 409 rather than silently overwriting newer data.
     */
    await customStatement(
      "UPDATE product_records SET server_version = 1 "
      "WHERE server_version IS NULL "
      "AND sync_status IN ('synced', 'pendingUpdate', 'pendingDelete');",
    );
  }

  Future<void> _ensureProductDiscoveryGovernorateColumn(Migrator m) async {
    /*
     * Historical databases and test fixtures may legitimately lack the
     * Product Discovery table.
     *
     * In that case create the current table forward-only instead of issuing
     * ALTER TABLE against a non-existent table.
     */
    final existingTables = await customSelect(
      "SELECT 1 FROM sqlite_master "
      "WHERE type = 'table' "
      "AND name = 'product_discovery_records' "
      "LIMIT 1;",
    ).get();

    if (existingTables.isEmpty) {
      await m.createTable(productDiscoveryRecords);

      return;
    }

    /*
     * Existing Product Discovery data must be preserved.
     * Only add the v10 governorate column when it is missing.
     */
    final columns = await customSelect(
      "PRAGMA table_info('product_discovery_records')",
    ).get();

    final hasGovernorate = columns.any(
      (row) => row.data['name'] == 'supplier_governorate',
    );

    if (!hasGovernorate) {
      await m.addColumn(
        productDiscoveryRecords,
        productDiscoveryRecords.supplierGovernorate,
      );
    }
  }

  Future<void> _ensureProductPublishAttemptTable(Migrator m) async {
    final existingTables = await customSelect(
      "SELECT 1 FROM sqlite_master "
      "WHERE type = 'table' "
      "AND name = 'product_publish_attempt_records' "
      "LIMIT 1;",
    ).get();

    if (existingTables.isEmpty) {
      await m.createTable(productPublishAttemptRecords);
    }
  }

  /// A server snapshot scoped to the user; the generated Drift schema stays
  /// unchanged because this table is accessed through parameterized SQL.
  Future<void> _createSupplierDiscoveryCache() => customStatement('''
    CREATE TABLE IF NOT EXISTS supplier_discovery_cache (
      user_id TEXT NOT NULL,
      supplier_id TEXT NOT NULL,
      name TEXT NOT NULL,
      PRIMARY KEY (user_id, supplier_id)
    )
  ''');

  /// Clears local cached records owned by [userId] without touching other
  /// accounts or historical NULL-owner rows.
  ///
  /// When [preservePendingSync] is true (default for logout / session expiry),
  /// unsynced Outbox operations, pending products, carts, orders, and offline
  /// attendance records are preserved so no local work is lost.
  Future<void> clearUserData(
    String userId, {
    bool preservePendingSync = true,
  }) async {
    final normalizedUserId = userId.trim();
    if (normalizedUserId.isEmpty) {
      return;
    }

    await transaction(() async {
      await (delete(notificationRecords)
            ..where((t) => t.userId.equals(normalizedUserId)))
          .go();
      await (delete(businessMembershipCacheRecords)
            ..where((t) => t.ownerUserId.equals(normalizedUserId)))
          .go();
      await (delete(businessLocationCacheRecords)
            ..where((t) => t.ownerUserId.equals(normalizedUserId)))
          .go();
      await customStatement(
        'DELETE FROM supplier_discovery_cache WHERE user_id = ?',
        <Object>[normalizedUserId],
      );

      if (preservePendingSync) {
        await (delete(productRecords)..where(
              (t) =>
                  t.ownerUserId.equals(normalizedUserId) &
                  t.syncStatus.equals('synced'),
            ))
            .go();
        return;
      }

      // Full purge for this user only (when caller explicitly opts out of
      // preserving pending offline work).
      final userCartIds = (await (select(cartRecords)
                ..where((t) => t.ownerUserId.equals(normalizedUserId)))
              .get())
          .map((row) => row.id)
          .toList(growable: false);
      if (userCartIds.isNotEmpty) {
        await (delete(cartItemRecords)
              ..where((t) => t.cartId.isIn(userCartIds)))
            .go();
      }
      await (delete(cartRecords)
            ..where((t) => t.ownerUserId.equals(normalizedUserId)))
          .go();
      await (delete(cartActiveSelectionRecords)
            ..where((t) => t.ownerUserId.equals(normalizedUserId)))
          .go();

      final userOrderIds = (await (select(orderRecords)
                ..where((t) => t.ownerUserId.equals(normalizedUserId)))
              .get())
          .map((row) => row.id)
          .toList(growable: false);
      if (userOrderIds.isNotEmpty) {
        await (delete(orderItemRecords)
              ..where((t) => t.orderId.isIn(userOrderIds)))
            .go();
        await (delete(orderRecipientRecords)
              ..where((t) => t.orderId.isIn(userOrderIds)))
            .go();
      }
      await (delete(orderRecords)
            ..where((t) => t.ownerUserId.equals(normalizedUserId)))
          .go();

      await (delete(productRecords)
            ..where((t) => t.ownerUserId.equals(normalizedUserId)))
          .go();
      await (delete(productPublishAttemptRecords)
            ..where((t) => t.ownerUserId.equals(normalizedUserId)))
          .go();
      await (delete(syncOperations)
            ..where((t) => t.ownerUserId.equals(normalizedUserId)))
          .go();
      await (delete(employeeWorkScheduleRecords)
            ..where((t) => t.ownerUserId.equals(normalizedUserId)))
          .go();
      await (delete(attendanceRecords)
            ..where((t) => t.ownerUserId.equals(normalizedUserId)))
          .go();
      await (delete(attendanceRestoreEvents)
            ..where((t) => t.ownerUserId.equals(normalizedUserId)))
          .go();
      await (delete(attendanceRestoreProgressRecords)
            ..where((t) => t.ownerUserId.equals(normalizedUserId)))
          .go();
      await (delete(employeeLeaveRecords)
            ..where((t) => t.ownerUserId.equals(normalizedUserId)))
          .go();
    });
  }

  /// Removes all local Drift data across every table.
  /// Intended only for explicit device-wide local resets.
  Future<void> wipeAllUserData() async {
    await transaction(() async {
      await delete(cartItemRecords).go();
      await delete(cartRecords).go();
      await delete(cartActiveSelectionRecords).go();
      await delete(orderRecipientRecords).go();
      await delete(orderItemRecords).go();
      await delete(orderRecords).go();
      await delete(productPublishAttemptRecords).go();
      await delete(productRecords).go();
      await delete(productDiscoveryRecords).go();
      await delete(syncOperations).go();
      await delete(notificationRecords).go();
      await delete(attendanceRestoreEvents).go();
      await delete(attendanceRestoreProgressRecords).go();
      await delete(employeeWorkScheduleRecords).go();
      await delete(attendanceRecords).go();
      await delete(employeeLeaveRecords).go();
      await delete(businessMembershipCacheRecords).go();
      await delete(businessLocationCacheRecords).go();
      await customStatement('DELETE FROM supplier_discovery_cache');
    });
  }
}
