import 'package:drift/drift.dart';

class Stores extends Table {
  @override
  String get tableName => 'stores';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  DateTimeColumn get deletionRequestedAt => dateTime().nullable()();
  DateTimeColumn get deletionScheduledAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalSessions extends Table {
  @override
  String get tableName => 'local_sessions';

  TextColumn get id => text().withDefault(const Constant('active'))();
  TextColumn get activeStoreId => text().nullable()();
  TextColumn get activeUserId => text().nullable()();
  TextColumn get activeDeviceId => text().nullable()();
  TextColumn get activeUserRole => text().nullable()();
  TextColumn get activeUserName => text().nullable()();
  TextColumn get activeStoreName => text().nullable()();
  TextColumn get activeUserEmail => text().nullable()();
  TextColumn get subscriptionToken => text().nullable()();
  TextColumn get subscriptionPlan => text().nullable()();
  TextColumn get subscriptionStatus => text().nullable()();
  TextColumn get trialEndsAtIso => text().nullable()();
  TextColumn get currentPeriodEndsAtIso => text().nullable()();
  TextColumn get graceEndsAtIso => text().nullable()();
  TextColumn get storeStatus => text().nullable()();
  TextColumn get scheduledDeleteAtIso => text().nullable()();
  TextColumn get lastServerTimeIso => text().nullable()();
  TextColumn get lastOnlineAtIso => text().nullable()();
  TextColumn get lastObservedWallIso => text().nullable()();
  IntColumn get lastSyncSeq => integer().withDefault(const Constant(0))();
  BoolColumn get hppHydrated => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class StaffDirectory extends Table {
  @override
  String get tableName => 'staff_directory';

  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get name => text()();
  TextColumn get email => text().nullable()();
  TextColumn get role => text()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  TextColumn get pinOfflineVerifier => text().nullable()();
  TextColumn get avatarUrl => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Categories extends Table {
  @override
  String get tableName => 'categories';

  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class VariantGroups extends Table {
  @override
  String get tableName => 'variant_groups';

  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get name => text()();
  BoolColumn get isRequired => boolean().withDefault(const Constant(false))();
  TextColumn get selectionType => text().withDefault(const Constant('single'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class VariantOptions extends Table {
  @override
  String get tableName => 'variant_options';

  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get groupId => text()();
  TextColumn get name => text()();
  IntColumn get extraPrice => integer().withDefault(const Constant(0))();
  IntColumn get extraCostPrice => integer().nullable()();
  BoolColumn get isAvailable => boolean().withDefault(const Constant(true))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Products extends Table {
  @override
  String get tableName => 'products';

  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get name => text()();
  IntColumn get sellPrice => integer()();
  IntColumn get costPrice => integer().nullable()();
  BoolColumn get isOpenPrice => boolean().withDefault(const Constant(false))();
  TextColumn get sku => text().nullable()();
  TextColumn get unit => text().withDefault(const Constant('pcs'))();
  BoolColumn get allowDecimalQty => boolean().withDefault(const Constant(false))();
  BoolColumn get trackStock => boolean().withDefault(const Constant(false))();
  RealColumn get stockQty => real().withDefault(const Constant(0.0))();
  TextColumn get status => text().withDefault(const Constant('available'))();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get localImagePath => text().nullable()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class ProductVariantGroups extends Table {
  @override
  String get tableName => 'product_variant_groups';

  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get productId => text()();
  TextColumn get variantGroupId => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class StockMovements extends Table {
  @override
  String get tableName => 'stock_movements';

  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get productId => text()();
  TextColumn get userId => text()();
  TextColumn get orderId => text().nullable()();
  TextColumn get type => text()();
  RealColumn get deltaQty => real()();
  RealColumn get balanceAfter => real()();
  TextColumn get reason => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Shifts extends Table {
  @override
  String get tableName => 'shifts';

  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get userId => text()();
  TextColumn get deviceId => text()();
  IntColumn get openingCash => integer()();
  DateTimeColumn get openedAt => dateTime()();
  DateTimeColumn get closedAt => dateTime().nullable()();
  IntColumn get countedCash => integer().nullable()();
  IntColumn get expectedCash => integer().nullable()();
  IntColumn get cashDifference => integer().nullable()();
  TextColumn get status => text().withDefault(const Constant('open'))();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class CashMovements extends Table {
  @override
  String get tableName => 'cash_movements';

  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get shiftId => text().nullable()();
  TextColumn get userId => text()();
  TextColumn get orderId => text().nullable()();
  TextColumn get type => text()();
  IntColumn get amount => integer()();
  TextColumn get reason => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Reservations extends Table {
  @override
  String get tableName => 'reservations';

  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get customerName => text()();
  TextColumn get phone => text()();
  DateTimeColumn get reservedAt => dateTime()();
  IntColumn get partySize => integer()();
  TextColumn get tableNumber => text().nullable()();
  TextColumn get notes => text().nullable()();
  IntColumn get dpAmount => integer().withDefault(const Constant(0))();
  TextColumn get dpPaymentMethod => text().nullable()();
  TextColumn get dpShiftId => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get orderId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Orders extends Table {
  @override
  String get tableName => 'orders';

  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get shiftId => text().nullable()();
  TextColumn get cashierId => text()();
  TextColumn get deviceId => text().nullable()();
  TextColumn get reservationId => text().nullable()();
  TextColumn get receiptNumber => text()();
  TextColumn get status => text().withDefault(const Constant('open'))();
  TextColumn get orderType => text().nullable()();
  TextColumn get tableNumber => text().nullable()();
  TextColumn get customerName => text().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isSavedOpenBill => boolean().withDefault(const Constant(false))();
  DateTimeColumn get kitchenPrintedAt => dateTime().nullable()();
  IntColumn get subtotal => integer().withDefault(const Constant(0))();
  TextColumn get discountType => text().nullable()();
  IntColumn get discountValue => integer().withDefault(const Constant(0))();
  IntColumn get discountAmount => integer().withDefault(const Constant(0))();
  IntColumn get dpDeduction => integer().withDefault(const Constant(0))();
  IntColumn get serviceAmount => integer().withDefault(const Constant(0))();
  IntColumn get taxAmount => integer().withDefault(const Constant(0))();
  BoolColumn get taxInclusive => boolean().withDefault(const Constant(false))();
  IntColumn get roundingAmount => integer().withDefault(const Constant(0))();
  IntColumn get totalAmount => integer().withDefault(const Constant(0))();
  IntColumn get paidAmount => integer().withDefault(const Constant(0))();
  IntColumn get totalCostAmount => integer().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get cancelledAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class OrderItems extends Table {
  @override
  String get tableName => 'order_items';

  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get orderId => text()();
  TextColumn get productId => text().nullable()();
  TextColumn get productName => text()();
  TextColumn get unit => text().withDefault(const Constant('pcs'))();
  RealColumn get qty => real()();
  IntColumn get unitPrice => integer()();
  IntColumn get unitCostPrice => integer().nullable()();
  TextColumn get discountType => text().nullable()();
  IntColumn get discountValue => integer().withDefault(const Constant(0))();
  IntColumn get discountAmount => integer().withDefault(const Constant(0))();
  IntColumn get lineTotal => integer()();
  IntColumn get lineCostTotal => integer().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isVoided => boolean().withDefault(const Constant(false))();
  TextColumn get voidReason => text().nullable()();
  TextColumn get voidedById => text().nullable()();
  DateTimeColumn get voidedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class OrderItemOptions extends Table {
  @override
  String get tableName => 'order_item_options';

  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get orderItemId => text()();
  TextColumn get variantGroupName => text()();
  TextColumn get variantOptionName => text()();
  IntColumn get extraPrice => integer().withDefault(const Constant(0))();
  IntColumn get extraCostPrice => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class OrderPayments extends Table {
  @override
  String get tableName => 'order_payments';

  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get orderId => text()();
  TextColumn get shiftId => text().nullable()();
  TextColumn get cashierId => text()();
  IntColumn get partIndex => integer().withDefault(const Constant(1))();
  TextColumn get splitLabel => text().nullable()();
  TextColumn get method => text()();
  IntColumn get amount => integer()();
  IntColumn get receivedAmount => integer().nullable()();
  IntColumn get changeAmount => integer().withDefault(const Constant(0))();
  TextColumn get referenceNumber => text().nullable()();
  DateTimeColumn get paidAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class CancelRequests extends Table {
  @override
  String get tableName => 'cancel_requests';

  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get orderId => text()();
  TextColumn get requestedById => text()();
  TextColumn get approvedById => text().nullable()();
  TextColumn get reason => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get decisionNote => text().nullable()();
  DateTimeColumn get decidedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class StoreSettingsLocal extends Table {
  @override
  String get tableName => 'store_settings';

  TextColumn get storeId => text()();
  BoolColumn get enableTablesOrderType => boolean().withDefault(const Constant(true))();
  BoolColumn get enableKitchenReceipt => boolean().withDefault(const Constant(true))();
  BoolColumn get enableReservations => boolean().withDefault(const Constant(false))();
  TextColumn get storeQrisImageUrl => text().nullable()();
  TextColumn get localQrisPath => text().nullable()();
  TextColumn get timezone => text().withDefault(const Constant('Asia/Jakarta'))();
  BoolColumn get taxEnabled => boolean().withDefault(const Constant(false))();
  RealColumn get taxRate => real().withDefault(const Constant(11.0))();
  BoolColumn get taxInclusive => boolean().withDefault(const Constant(false))();
  BoolColumn get serviceEnabled => boolean().withDefault(const Constant(false))();
  RealColumn get serviceRate => real().withDefault(const Constant(5.0))();
  IntColumn get roundingUnit => integer().withDefault(const Constant(0))();
  RealColumn get cashierMaxDiscountPct => real().withDefault(const Constant(10.0))();
  IntColumn get cashDiffAlertThreshold => integer().withDefault(const Constant(10000))();
  RealColumn get lowStockThreshold => real().withDefault(const Constant(5.0))();
  TextColumn get txNotifMode => text().withDefault(const Constant('every'))();
  IntColumn get txNotifMinAmount => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {storeId};
}

class ReceiptSettingsLocal extends Table {
  @override
  String get tableName => 'receipt_settings';

  TextColumn get storeId => text()();
  TextColumn get logoUrl => text().nullable()();
  TextColumn get localLogoPath => text().nullable()();
  TextColumn get headerStoreName => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get footerText => text().nullable()();
  BoolColumn get showCashierName => boolean().withDefault(const Constant(true))();
  BoolColumn get showTableNumber => boolean().withDefault(const Constant(true))();
  BoolColumn get showOrderType => boolean().withDefault(const Constant(true))();
  BoolColumn get showCustomerName => boolean().withDefault(const Constant(true))();
  BoolColumn get showTaxDetail => boolean().withDefault(const Constant(true))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {storeId};
}

class PrintLogs extends Table {
  @override
  String get tableName => 'print_logs';

  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get orderId => text().nullable()();
  TextColumn get shiftId => text().nullable()();
  TextColumn get userId => text()();
  TextColumn get deviceId => text().nullable()();
  TextColumn get printType => text()();
  IntColumn get copyNumber => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncOutbox extends Table {
  @override
  String get tableName => 'sync_outbox';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get mutationId => text().unique()();
  TextColumn get kind => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get action => text()();
  TextColumn get endpoint => text().nullable()();
  TextColumn get method => text().nullable()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get clientUpdatedAt => dateTime()();
  TextColumn get status => text()();
  TextColumn get approvalAction => text().nullable()();
  TextColumn get errorCode => text().nullable()();
  TextColumn get errorMessage => text().nullable()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
}

class AppPrefs extends Table {
  @override
  String get tableName => 'app_prefs';

  TextColumn get key => text()();
  TextColumn get valueJson => text()();

  @override
  Set<Column> get primaryKey => {key};
}
