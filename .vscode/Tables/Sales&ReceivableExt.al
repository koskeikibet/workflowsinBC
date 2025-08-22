tableextension 50105 Voucher extends "Sales & Receivables Setup"
{
    fields
    {
        field(50005; "Direct Voucher"; Code[25])
        {
            DataClassification = ToBeClassified;
            TableRelation = "No. Series";
        }
    }

    keys
    {
        // Add changes to keys here
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;
}