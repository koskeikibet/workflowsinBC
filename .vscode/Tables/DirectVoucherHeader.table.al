table 50100 "Direct Voucher Header"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            Editable = false;
            DataClassification = CustomerContent;

            trigger OnValidate()
            var
                SalesReceivable: Record "Sales & Receivables Setup";
                NoSeriesMgt: Codeunit "No. Series";
            begin
                if "No." <> xRec."No." then begin
                    SalesReceivable.Get();
                    NoSeriesMgt.TestManual(SalesReceivable."Direct Voucher");
                    "No. Series" := '';
                end;
            end;
        }

        field(2; "Vendor No."; Code[20])
        {
            TableRelation = Vendor;
        }

        field(3; "Currency Code"; Code[10])
        {
            DataClassification = CustomerContent;
            TableRelation = Currency.Code;
        }

        field(4; "Payment Mode"; Enum "Pay Mode")
        {
            DataClassification = ToBeClassified;
        }

        field(5; "Status"; Enum "Direct Voucher Status")
        {
            DataClassification = ToBeClassified;
            // Editable = false;
        }

        field(6; "Initiated By"; Code[50])
        {
            DataClassification = SystemMetadata;
        }

        field(7; "Initiated DateTime"; DateTime)
        {
            DataClassification = SystemMetadata;
        }

        field(8; "No. Series"; Code[20])
        {
            Caption = 'No. Series';
            Editable = false;
            TableRelation = "No. Series";
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        SalesReceivable.Get();
        SalesReceivable.TestField("Direct Voucher");

        if "No." = '' then begin
            "No." := NoSeriesMgt.GetNextNo(SalesReceivable."Direct Voucher", WorkDate(), true);
            "No. Series" := SalesReceivable."Direct Voucher";
        end;

        "Initiated By" := UserId;
        "Initiated DateTime" := CurrentDateTime;
    end;

    var
        SalesReceivable: Record "Sales & Receivables Setup";
        NoSeriesMgt: Codeunit "No. Series";
}
