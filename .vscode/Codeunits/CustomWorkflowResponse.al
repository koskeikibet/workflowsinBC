
codeunit 50123 "Custom Workflow Responses"
{

    trigger OnRun()
    begin
    end;

    var
        WFEventHandler: Codeunit "Workflow Event Handling";
        SwizzsoftWFEvents: Codeunit "Custom Workflow Events";
        WFResponseHandler: Codeunit "Workflow Response Handling";
        MsgToSend: Text[250];
        CompanyInfo: Record "Company Information";


    procedure AddResponsesToLib()
    begin
        AddResponsePredecessors();
    end;


    procedure AddResponsePredecessors()
    begin

        //13. Sacco Transfers
        WFResponseHandler.AddResponsePredecessor(WFResponseHandler.SendApprovalRequestForApprovalCode, SwizzsoftWFEvents.RunWorkflowOnSendInternalTransfersTransactionsForApprovalCode);

        WFResponseHandler.AddResponsePredecessor(WFResponseHandler.SetStatusToPendingApprovalCode, SwizzsoftWFEvents.RunWorkflowOnSendInternalTransfersTransactionsForApprovalCode);

        WFResponseHandler.AddResponsePredecessor(WFResponseHandler.CancelAllApprovalRequestsCode, SwizzsoftWFEvents.RunWorkflowOnSendInternalTransfersTransactionsForApprovalCode);


        //-----------------------------End AddOn--------------------------------------------------------------------------------------
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnExecuteWorkflowResponse', '', true, true)]
    procedure SetStatusToPendingApproval(var Variant: Variant)
    var
        RecRef: RecordRef;
        IsHandled: Boolean;

        // ATMApplications: record "ATM Card Applications";
        DirectVoucher: record "Direct Voucher Header";
    begin
        case RecRef.Number of
            //DirectVoucher
            Database::"Direct Voucher Header":
                begin
                    RecRef.SetTable(DirectVoucher);
                    DirectVoucher.Validate(Status, DirectVoucher.Status::PendingApproval);
                    DirectVoucher.Modify(true);
                    Variant := DirectVoucher;

                end;
        end;
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnOpenDocument', '', true, true)]
    local procedure OnOpenDocument(RecRef: RecordRef; var Handled: Boolean)
    var
        DirectVoucher: Record "Direct Voucher Header";

    begin
        case RecRef.Number of
            //DirectVoucher
            DATABASE::"Direct Voucher Header":
                begin
                    RecRef.SetTable(DirectVoucher);
                    DirectVoucher.Status := DirectVoucher.Status::Open;
                    DirectVoucher.Modify(true);
                    Handled := true;
                end;
        end

    end;

    [EventSubscriber(ObjectType::Codeunit, codeunit::"Approvals Mgmt.", 'OnSetStatusToPendingApproval', '', false, false)]
    procedure OnSetStatusToPendingApproval(RecRef: RecordRef; var Variant: Variant; var IsHandled: Boolean)
    var
        // LeaveApplication: Record "HR Leave Application";
        DirectVoucher: Record "Direct Voucher Header";
    begin
        RecRef.GetTable(Variant);
        case RecRef.Number of

            //DirectVoucher
            Database::"Direct Voucher Header":
                begin
                    RecRef.SetTable(DirectVoucher);
                    DirectVoucher.Validate(Status, DirectVoucher.Status::PendingApproval);
                    DirectVoucher.Modify(true);
                    IsHandled := true;
                end;
        end;
    end;



    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnReleaseDocument', '', true, true)]
    local procedure OnReleaseDocument(RecRef: RecordRef; var Handled: Boolean)
    var
        DirectVoucher: Record "Direct Voucher Header";
    begin
        case RecRef.Number of
            //"Sacco Transfers"
            DATABASE::"Direct Voucher Header":
                begin
                    // RecRef.SetTable(DirectVoucher);
                    // DirectVoucher.Status := DirectVoucher.Status::Approved;
                    // DirectVoucher.Modify(true);
                    // Handled := true;

                    // Refresh record to avoid stale data modify error
                    if DirectVoucher.Get(DirectVoucher."No.") then begin
                        DirectVoucher.Status := DirectVoucher.Status::Approved;
                        DirectVoucher.Modify(true);
                        Handled := true;
                    end;
                end;
        end;

    end;
}
