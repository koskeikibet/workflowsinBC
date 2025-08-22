page 50102 "Direct Voucher Lines"
{
    PageType = ListPart;
    SourceTable = "Direct Voucher Line";
    ApplicationArea = All;
    UsageCategory = None; // Since it's used as a subpage

    layout
    {
        area(content)
        {
            repeater("Voucher Lines")
            {
                field("G/L Account No."; Rec."G/L Account No.")
                {
                    ApplicationArea = All;
                }

                field(Amount; Rec.Amount)
                {
                    ApplicationArea = All;
                }

                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}
