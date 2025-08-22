report 50100 "Direct Voucher Print"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = './Layout/DirectVoucherPrint.rdlc';

    dataset
    {
        dataitem("Direct Voucher Header"; "Direct Voucher Header")
        {
            column(No_; "No.") { }
            column(VendorNo; "Vendor No.") { }
            column(CurrencyCode; "Currency Code") { }
            column(PaymentMode; "Payment Mode") { }
            column(Status; Status) { }
            column(InitiatedBy; "Initiated By") { }
            column(InitiatedDateTime; "Initiated DateTime") { }

            dataitem("Direct Voucher Line"; "Direct Voucher Line")
            {
                DataItemLink = "Document No." = field("No.");
                column(GLAccountNo; "G/L Account No.") { }
                column(Amount; Amount) { }
                column(Description; Description) { }
            }
        }
    }

    requestpage { layout { area(content) { } } }
}
