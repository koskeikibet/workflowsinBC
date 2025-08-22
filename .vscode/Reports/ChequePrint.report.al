report 50101 "Direct Voucher Cheque Print"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = './Layout/ChequePrint.rdlc';
    dataset
    {
        dataitem("Direct Voucher Header"; "Direct Voucher Header")
        {
            DataItemTableView = where("Payment Mode" = const(Cheque));

            column(No_; "No.") { }
            column(VendorNo; "Vendor No.") { }
            column(CurrencyCode; "Currency Code") { }
            column(AmountTotal; CalcAmount()) { }

            trigger OnAfterGetRecord()
            begin
                // Calculate total amount from lines
            end;
        }
    }

    requestpage { layout { area(content) { } } }

    local procedure CalcAmount(): Decimal
    var
        Line: Record "Direct Voucher Line";
        Total: Decimal;
    begin
        Line.SetRange("Document No.", "Direct Voucher Header"."No.");
        if Line.FindSet() then
            repeat
                Total += Line.Amount;
            until Line.Next() = 0;
        exit(Total);
    end;
}
