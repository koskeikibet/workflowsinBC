permissionset 50100 "Voucher Permissions"
{
    Assignable = true;
    Caption = 'Direct Voucher: Full Access';

    Permissions =
        tabledata "Direct Voucher Header" = RIMD,  // Full access to voucher header
        tabledata "Direct Voucher Line" = RIMD,    // Full access to voucher lines
        tabledata "No. Series" = R,                // To fetch number series
        tabledata "Currency" = R,                  // Needed for CurrencyCode lookup
        tabledata "Vendor" = R,                    // Needed for Vendor No. lookup
        report "Direct Voucher Print" = X,         // Access to standard voucher print
        report "Direct Voucher Cheque Print" = X;  // Access to cheque print version
}
