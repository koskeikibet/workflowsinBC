pageextension 50105 voucher extends "Sales & Receivables Setup"
{
    layout
    {
        addlast("Number Series")
        {
            field("Direct Voucher"; Rec."Direct Voucher")
            {
                ApplicationArea = All;

            }
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}