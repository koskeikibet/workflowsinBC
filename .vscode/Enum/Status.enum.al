enum 50101 "Direct Voucher Status"
{
    Extensible = true;
    Caption = 'Direct Voucher Status';

    value(0; Open) { Caption = 'Open'; }
    value(1; PendingApproval) { Caption = 'Pending Approval'; }
    value(2; Approved) { Caption = 'Approved'; }
    value(3; Posted) { Caption = 'Posted'; }
    value(4; Rejected) { Caption = 'Rejected'; }
}
