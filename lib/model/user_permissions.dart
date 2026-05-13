// ignore_for_file: avoid_print

/// Maps every permission column from [dbo].[tbl_UserAccounts] to a Dart bool.
/// The database stores 1 for access granted and an empty/null value for no access.
/// [fromJson] therefore treats any non-null, non-empty, non-zero value as true.
class UserPermissions {
  // ── Identity ─────────────────────────────────────────────────────────────
  final String? locaCode;
  final String? userCode;
  final String? cName;
  final String? userName;
  final String? userType;
  final String? pinnumber;
  final String? loginLocaCode;

  // ── Item permissions ─────────────────────────────────────────────────────
  final bool chkAddItem;
  final bool chkEditItem;
  final bool chkDelItem;

  // ── Category permissions ──────────────────────────────────────────────────
  final bool chkAddCat;
  final bool chkEditCat;
  final bool chkDelCat;

  // ── Supplier permissions ──────────────────────────────────────────────────
  final bool chkAddSup;
  final bool chkEditSup;
  final bool chkDelSup;

  // ── Customer permissions ──────────────────────────────────────────────────
  final bool chkAddCus;
  final bool chkEditCus;
  final bool chkDelCus;

  // ── Employee permissions ──────────────────────────────────────────────────
  final bool chkAddEmp;
  final bool chkEditEmp;
  final bool chkDelEmp;

  // ── User management ───────────────────────────────────────────────────────
  final bool chkAddUser;
  final bool chkEditUser;
  final bool chkDelUser;
  final bool chkUserControl;
  final bool chkUserControlOption;

  // ── Purchase ──────────────────────────────────────────────────────────────
  final bool chkPurchase;
  final bool chkPurchaseR;
  final bool chkClearPurchase;
  final bool chkCancelPurchase;
  final bool chkEditPurchase;
  final bool chkHoldPurchase;
  final bool chkProceedGRN;

  // ── Invoice ───────────────────────────────────────────────────────────────
  final bool chkInvoice;
  final bool chkInvoiceR;
  final bool chkPrintInvoice;
  final bool chkClearInvoice;
  final bool chkCancelInvoice;
  final bool chkEditInvoice;
  final bool chkHoldInvoice;
  final bool chkMakeQuotation;
  final bool chkMakeDNote;
  final bool chkMakeReceipt;
  final bool chkDeleteHoldInv;
  final bool chkCreditSales;
  final bool chkPrintDaySummery;

  // ── Financial ─────────────────────────────────────────────────────────────
  final bool chkPayDue;
  final bool chkQtyAdjust;
  final bool chkCashDenomination;
  final bool chkCashDiscount;
  final bool chkEmpDiscount;
  final bool chkUpdateCashDenomination;
  final bool chkViewCashDenominationRpt;
  final bool chkPaidOut;
  final bool chkSalaryPayment;
  final bool chkAddIncome;
  final bool chkAddExpenses;
  final bool chkProceedIncome;
  final bool chkProceedExpenses;
  final bool chkAccountDet;

  // ── Reports ───────────────────────────────────────────────────────────────
  final bool chkEmpRpt;
  final bool chkCusRpt;
  final bool chkCatRpt;
  final bool chkSupRpt;
  final bool chkItemRpt;
  final bool chkStockRpt;

  // ── Miscellaneous ─────────────────────────────────────────────────────────
  final bool chkViewHome;
  final bool chkPriceChange;
  final bool chkChangeDate;
  final bool chkAddDCat;
  final bool chkEditDCat;
  final bool chkVenUpdate;
  final bool chkDescUpdate;
  final bool chkAddVatDet;
  final bool chkShowUPrice;
  final bool chkShowCost;
  final bool chkAddJBN;
  final bool chkUpdateJBN;
  final bool chkDeleteJBN;
  final bool chkChangeLocation;
  final bool chkStockReplace;
  final bool chkStockeTransfer;

  // ── Bank ──────────────────────────────────────────────────────────────────
  final bool chkAddBank;
  final bool chkEditBank;
  final bool chkDelBank;
  final bool chkAddDeposit;
  final bool chkAddWithdraw;

  // ── Web / sync ────────────────────────────────────────────────────────────
  final bool chkWebAccess;
  final bool chkDataSync;
  final bool chkTOGReceived;

  // ── Cheque / price ────────────────────────────────────────────────────────
  final bool chkEditChqDetails;
  final bool chkUpdateItemPrice;
  final bool chkDeleteItemPrice;

  // ── Access flags (used at login) ──────────────────────────────────────────
  final bool seReportsLogin;

  const UserPermissions({
    this.locaCode,
    this.userCode,
    this.cName,
    this.userName,
    this.userType,
    this.pinnumber,
    this.loginLocaCode,
    this.chkAddItem = false,
    this.chkEditItem = false,
    this.chkDelItem = false,
    this.chkAddCat = false,
    this.chkEditCat = false,
    this.chkDelCat = false,
    this.chkAddSup = false,
    this.chkEditSup = false,
    this.chkDelSup = false,
    this.chkAddCus = false,
    this.chkEditCus = false,
    this.chkDelCus = false,
    this.chkAddEmp = false,
    this.chkEditEmp = false,
    this.chkDelEmp = false,
    this.chkAddUser = false,
    this.chkEditUser = false,
    this.chkDelUser = false,
    this.chkUserControl = false,
    this.chkUserControlOption = false,
    this.chkPurchase = false,
    this.chkPurchaseR = false,
    this.chkClearPurchase = false,
    this.chkCancelPurchase = false,
    this.chkEditPurchase = false,
    this.chkHoldPurchase = false,
    this.chkProceedGRN = false,
    this.chkInvoice = false,
    this.chkInvoiceR = false,
    this.chkPrintInvoice = false,
    this.chkClearInvoice = false,
    this.chkCancelInvoice = false,
    this.chkEditInvoice = false,
    this.chkHoldInvoice = false,
    this.chkMakeQuotation = false,
    this.chkMakeDNote = false,
    this.chkMakeReceipt = false,
    this.chkDeleteHoldInv = false,
    this.chkCreditSales = false,
    this.chkPrintDaySummery = false,
    this.chkPayDue = false,
    this.chkQtyAdjust = false,
    this.chkCashDenomination = false,
    this.chkCashDiscount = false,
    this.chkEmpDiscount = false,
    this.chkUpdateCashDenomination = false,
    this.chkViewCashDenominationRpt = false,
    this.chkPaidOut = false,
    this.chkSalaryPayment = false,
    this.chkAddIncome = false,
    this.chkAddExpenses = false,
    this.chkProceedIncome = false,
    this.chkProceedExpenses = false,
    this.chkAccountDet = false,
    this.chkEmpRpt = false,
    this.chkCusRpt = false,
    this.chkCatRpt = false,
    this.chkSupRpt = false,
    this.chkItemRpt = false,
    this.chkStockRpt = false,
    this.chkViewHome = false,
    this.chkPriceChange = false,
    this.chkChangeDate = false,
    this.chkAddDCat = false,
    this.chkEditDCat = false,
    this.chkVenUpdate = false,
    this.chkDescUpdate = false,
    this.chkAddVatDet = false,
    this.chkShowUPrice = false,
    this.chkShowCost = false,
    this.chkAddJBN = false,
    this.chkUpdateJBN = false,
    this.chkDeleteJBN = false,
    this.chkChangeLocation = false,
    this.chkStockReplace = false,
    this.chkStockeTransfer = false,
    this.chkAddBank = false,
    this.chkEditBank = false,
    this.chkDelBank = false,
    this.chkAddDeposit = false,
    this.chkAddWithdraw = false,
    this.chkWebAccess = false,
    this.chkDataSync = false,
    this.chkTOGReceived = false,
    this.chkEditChqDetails = false,
    this.chkUpdateItemPrice = false,
    this.chkDeleteItemPrice = false,
    this.seReportsLogin = false,
  });

  // ── Helpers ──────────────────────────────────────────────────────────────

  /// Converts a raw column value (int / String / null) to bool.
  /// The DB stores 1 for access and null/empty/"" for no access.
  static bool _toBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value == 1;
    final str = value.toString().trim();
    return str == '1' || str.toLowerCase() == 'true';
  }

  // ── Deserialization ───────────────────────────────────────────────────────

  factory UserPermissions.fromJson(Map<String, dynamic> json) {
    return UserPermissions(
      locaCode: json['LocaCode']?.toString(),
      userCode: json['UserCode']?.toString(),
      cName: json['CName']?.toString(),
      userName: json['UserName']?.toString(),
      userType: json['UserType']?.toString(),
      pinnumber: json['pinnumber']?.toString(),
      loginLocaCode: json['LoginLocaCode']?.toString(),
      chkAddItem: _toBool(json['chkAddItem']),
      chkEditItem: _toBool(json['chkEditItem']),
      chkDelItem: _toBool(json['chkDelItem']),
      chkAddCat: _toBool(json['chkAddCat']),
      chkEditCat: _toBool(json['chkEditCat']),
      chkDelCat: _toBool(json['chkDelCat']),
      chkAddSup: _toBool(json['chkAddSup']),
      chkEditSup: _toBool(json['chkEditSup']),
      chkDelSup: _toBool(json['chkDelSup']),
      chkAddCus: _toBool(json['chkAddCus']),
      chkEditCus: _toBool(json['chkEditCus']),
      chkDelCus: _toBool(json['chkDelCus']),
      chkAddEmp: _toBool(json['chkAddEmp']),
      chkEditEmp: _toBool(json['chkEditEmp']),
      chkDelEmp: _toBool(json['chkDelEmp']),
      chkAddUser: _toBool(json['chkAddUser']),
      chkEditUser: _toBool(json['chkEditUser']),
      chkDelUser: _toBool(json['chkDelUser']),
      chkUserControl: _toBool(json['chkUserControl']),
      chkUserControlOption: _toBool(json['chkUserControlOption']),
      chkPurchase: _toBool(json['chkPurchase']),
      chkPurchaseR: _toBool(json['chkPurchaseR']),
      chkClearPurchase: _toBool(json['chkClearPurchase']),
      chkCancelPurchase: _toBool(json['chkCancelPurchase']),
      chkEditPurchase: _toBool(json['chkEditPurchase']),
      chkHoldPurchase: _toBool(json['chkHoldPurchase']),
      chkProceedGRN: _toBool(json['chkProceedGRN']),
      chkInvoice: _toBool(json['chkInvoice']),
      chkInvoiceR: _toBool(json['chkInvoiceR']),
      chkPrintInvoice: _toBool(json['chkPrintInvoice']),
      chkClearInvoice: _toBool(json['chkClearInvoice']),
      chkCancelInvoice: _toBool(json['chkCancelInvoice']),
      chkEditInvoice: _toBool(json['chkEditInvoice']),
      chkHoldInvoice: _toBool(json['chkHoldInvoice']),
      chkMakeQuotation: _toBool(json['chkMakeQuotation']),
      chkMakeDNote: _toBool(json['chkMakeDNote']),
      chkMakeReceipt: _toBool(json['chkMakeReceipt']),
      chkDeleteHoldInv: _toBool(json['chkDeleteHoldInv']),
      chkCreditSales: _toBool(json['chkCreditSales']),
      chkPrintDaySummery: _toBool(json['chkPrintDaySummery']),
      chkPayDue: _toBool(json['chkPayDue']),
      chkQtyAdjust: _toBool(json['chkQtyAdjust']),
      chkCashDenomination: _toBool(json['chkCashDenomination']),
      chkCashDiscount: _toBool(json['chkCashDiscount']),
      chkEmpDiscount: _toBool(json['chkEmpDiscount']),
      chkUpdateCashDenomination: _toBool(json['chkUpdateCashDenomination']),
      chkViewCashDenominationRpt: _toBool(json['chkViewCashDenominationRpt']),
      chkPaidOut: _toBool(json['chkPaidOut']),
      chkSalaryPayment: _toBool(json['chkSalaryPayment']),
      chkAddIncome: _toBool(json['chkAddIncome']),
      chkAddExpenses: _toBool(json['chkAddExpenses']),
      chkProceedIncome: _toBool(json['chkProceedIncome']),
      chkProceedExpenses: _toBool(json['chkProceedExpenses']),
      chkAccountDet: _toBool(json['chkAccountDet']),
      chkEmpRpt: _toBool(json['chkEmpRpt']),
      chkCusRpt: _toBool(json['chkCusRpt']),
      chkCatRpt: _toBool(json['chkCatRpt']),
      chkSupRpt: _toBool(json['chkSupRpt']),
      chkItemRpt: _toBool(json['chkItemRpt']),
      chkStockRpt: _toBool(json['chkStockRpt']),
      chkViewHome: _toBool(json['chkViewHome']),
      chkPriceChange: _toBool(json['chkPriceChange']),
      chkChangeDate: _toBool(json['chkChangeDate']),
      chkAddDCat: _toBool(json['chkAddDCat']),
      chkEditDCat: _toBool(json['chkEditDCat']),
      chkVenUpdate: _toBool(json['chkVenUpdate']),
      chkDescUpdate: _toBool(json['chkDescUpdate']),
      chkAddVatDet: _toBool(json['chkAddVatDet']),
      chkShowUPrice: _toBool(json['chkShowUPrice']),
      chkShowCost: _toBool(json['chkShowCost']),
      chkAddJBN: _toBool(json['chkAddJBN']),
      chkUpdateJBN: _toBool(json['chkUpdateJBN']),
      chkDeleteJBN: _toBool(json['chkDeleteJBN']),
      chkChangeLocation: _toBool(json['chkChangeLocation']),
      chkStockReplace: _toBool(json['chkStockReplace']),
      chkStockeTransfer: _toBool(json['chkStockeTransfer']),
      chkAddBank: _toBool(json['chkAddBank']),
      chkEditBank: _toBool(json['chkEditBank']),
      chkDelBank: _toBool(json['chkDelBank']),
      chkAddDeposit: _toBool(json['chkAddDeposit']),
      chkAddWithdraw: _toBool(json['chkAddWithdraw']),
      chkWebAccess: _toBool(json['chkWebAccess']),
      chkDataSync: _toBool(json['chkDataSync']),
      chkTOGReceived: _toBool(json['chkTOGReceived']),
      chkEditChqDetails: _toBool(json['chkEditChqDetails']),
      chkUpdateItemPrice: _toBool(json['chkUpdateItemPrice']),
      chkDeleteItemPrice: _toBool(json['chkDeleteItemPrice']),
      seReportsLogin: _toBool(json['SeReportsLogin']),
    );
  }

  // ── Serialization (for SharedPreferences storage) ─────────────────────────

  Map<String, dynamic> toJson() => {
        'LocaCode': locaCode,
        'UserCode': userCode,
        'CName': cName,
        'UserName': userName,
        'UserType': userType,
        'pinnumber': pinnumber,
        'LoginLocaCode': loginLocaCode,
        'chkAddItem': chkAddItem,
        'chkEditItem': chkEditItem,
        'chkDelItem': chkDelItem,
        'chkAddCat': chkAddCat,
        'chkEditCat': chkEditCat,
        'chkDelCat': chkDelCat,
        'chkAddSup': chkAddSup,
        'chkEditSup': chkEditSup,
        'chkDelSup': chkDelSup,
        'chkAddCus': chkAddCus,
        'chkEditCus': chkEditCus,
        'chkDelCus': chkDelCus,
        'chkAddEmp': chkAddEmp,
        'chkEditEmp': chkEditEmp,
        'chkDelEmp': chkDelEmp,
        'chkAddUser': chkAddUser,
        'chkEditUser': chkEditUser,
        'chkDelUser': chkDelUser,
        'chkUserControl': chkUserControl,
        'chkUserControlOption': chkUserControlOption,
        'chkPurchase': chkPurchase,
        'chkPurchaseR': chkPurchaseR,
        'chkClearPurchase': chkClearPurchase,
        'chkCancelPurchase': chkCancelPurchase,
        'chkEditPurchase': chkEditPurchase,
        'chkHoldPurchase': chkHoldPurchase,
        'chkProceedGRN': chkProceedGRN,
        'chkInvoice': chkInvoice,
        'chkInvoiceR': chkInvoiceR,
        'chkPrintInvoice': chkPrintInvoice,
        'chkClearInvoice': chkClearInvoice,
        'chkCancelInvoice': chkCancelInvoice,
        'chkEditInvoice': chkEditInvoice,
        'chkHoldInvoice': chkHoldInvoice,
        'chkMakeQuotation': chkMakeQuotation,
        'chkMakeDNote': chkMakeDNote,
        'chkMakeReceipt': chkMakeReceipt,
        'chkDeleteHoldInv': chkDeleteHoldInv,
        'chkCreditSales': chkCreditSales,
        'chkPrintDaySummery': chkPrintDaySummery,
        'chkPayDue': chkPayDue,
        'chkQtyAdjust': chkQtyAdjust,
        'chkCashDenomination': chkCashDenomination,
        'chkCashDiscount': chkCashDiscount,
        'chkEmpDiscount': chkEmpDiscount,
        'chkUpdateCashDenomination': chkUpdateCashDenomination,
        'chkViewCashDenominationRpt': chkViewCashDenominationRpt,
        'chkPaidOut': chkPaidOut,
        'chkSalaryPayment': chkSalaryPayment,
        'chkAddIncome': chkAddIncome,
        'chkAddExpenses': chkAddExpenses,
        'chkProceedIncome': chkProceedIncome,
        'chkProceedExpenses': chkProceedExpenses,
        'chkAccountDet': chkAccountDet,
        'chkEmpRpt': chkEmpRpt,
        'chkCusRpt': chkCusRpt,
        'chkCatRpt': chkCatRpt,
        'chkSupRpt': chkSupRpt,
        'chkItemRpt': chkItemRpt,
        'chkStockRpt': chkStockRpt,
        'chkViewHome': chkViewHome,
        'chkPriceChange': chkPriceChange,
        'chkChangeDate': chkChangeDate,
        'chkAddDCat': chkAddDCat,
        'chkEditDCat': chkEditDCat,
        'chkVenUpdate': chkVenUpdate,
        'chkDescUpdate': chkDescUpdate,
        'chkAddVatDet': chkAddVatDet,
        'chkShowUPrice': chkShowUPrice,
        'chkShowCost': chkShowCost,
        'chkAddJBN': chkAddJBN,
        'chkUpdateJBN': chkUpdateJBN,
        'chkDeleteJBN': chkDeleteJBN,
        'chkChangeLocation': chkChangeLocation,
        'chkStockReplace': chkStockReplace,
        'chkStockeTransfer': chkStockeTransfer,
        'chkAddBank': chkAddBank,
        'chkEditBank': chkEditBank,
        'chkDelBank': chkDelBank,
        'chkAddDeposit': chkAddDeposit,
        'chkAddWithdraw': chkAddWithdraw,
        'chkWebAccess': chkWebAccess,
        'chkDataSync': chkDataSync,
        'chkTOGReceived': chkTOGReceived,
        'chkEditChqDetails': chkEditChqDetails,
        'chkUpdateItemPrice': chkUpdateItemPrice,
        'chkDeleteItemPrice': chkDeleteItemPrice,
        'SeReportsLogin': seReportsLogin,
      };
}
