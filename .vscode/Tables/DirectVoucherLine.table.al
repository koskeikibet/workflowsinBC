table 50101 "Direct Voucher Line"
{
    fields
    {
        field(1; "Document No."; Code[20]) { }
        field(2; "G/L Account No."; Code[20])
        {
            TableRelation = "G/L Account";
        }

        field(3; "Amount"; Decimal) { }
        field(4; "Description"; Text[100]) { }
    }

    keys
    {
        key(PK; "Document No.", "G/L Account No.") { Clustered = true; }
    }
}
