page 50100 "Direct Voucher Card"
{
    PageType = card;
    SourceTable = "Direct Voucher Header";
    ApplicationArea = All;
    layout
    {
        area(content)
        {
            group(Group)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = Basic, Suite;
                    Editable = false;
                }
                field("Vendor No."; Rec."Vendor No.") { }
                field("Currency Code"; Rec."Currency Code") { }
                field("Payment Mode"; Rec."Payment Mode") { }
                field("Status"; Rec."Status") { }
                field("Initiated By"; Rec."Initiated By") { Editable = true; }
                field("Initiated DateTime"; Rec."Initiated DateTime") { Editable = true; }
            }

            part(Lines; "Direct Voucher Lines")
            {
                SubPageLink = "Document No." = FIELD("No.");
                ApplicationArea = All;
            }
        }
    }

    actions
    {

        area(Processing)
        {
            action("Send Approval Request")
            {
                ApplicationArea = Basic;
                Caption = 'Send Approval Request';
                Image = SendApprovalRequest;
                Promoted = true;
                PromotedCategory = process;

                trigger OnAction()
                var
                    Approvals: Codeunit SwizzsoftApprovalsCodeUnit;
                begin
                    if Confirm('Send Approval Request ?', false) = false then begin
                        exit;
                    end else begin
                        Approvals.SendInternalTransfersTransactionsRequestForApproval(rec."No.", Rec);
                        CurrPage.Close();
                    end;
                end;
            }
            action("Cancel Approval Request")
            {
                ApplicationArea = Basic;
                Image = Cancel;
                Promoted = true;
                PromotedCategory = process;

                trigger OnAction()
                var
                    Approvals: Codeunit SwizzsoftApprovalsCodeUnit;
                begin
                    if Confirm('Cancel Approval Request ?', false) = false then begin
                        exit;
                    end else begin
                        Approvals.CancelInternalTransfersTransactionsRequestForApproval(rec."No.", Rec);
                        CurrPage.Close();
                    end;
                end;
            }
            action(Post)
            {
                ApplicationArea = All;
                Caption = 'Post';
                Image = Post;
                Promoted = true;
                PromotedCategory = Process;
                trigger OnAction()
                var
                    PostCU: Codeunit "DirectVoucherPosting";
                begin
                    PostCU.Post(Rec);
                end;
            }
            action("Print Voucher")
            {
                ApplicationArea = All;
                Caption = 'Print Voucher';
                Image = Print;
                Promoted = true;
                PromotedCategory = Process;
                trigger OnAction()
                begin
                    Report.RunModal(50101, true, false, Rec);
                end;
            }
        }
    }
}
