//Replacing Workflow Integration codeunit for membership functions
Codeunit 50133 "SwizzsoftApprovalsCodeUnit"
{

    trigger OnRun()
    begin

    end;

    var

        DirectVoucherTable: Record "Direct Voucher Header";


    var
        Psalmkitswfevents: Codeunit "Custom Workflow Events";
        NoWorkflowEnabledErr: Label 'No Approval workflow for this record type is enabled';
        WorkflowManagement: Codeunit "Workflow Management";






    //13)--------------------------------------------------------------------Send BOSATransactions For Approval start
    procedure SendInternalTransfersTransactionsRequestForApproval(InternalTransfersTransactions: Code[40]; var SaccoTransfers: Record "Direct Voucher Header")
    begin
        if FnCheckIfInternalTransfersTransactionsApprovalsWorkflowEnabled(SaccoTransfers) then begin
            FnOnSendInternalTransfersTransactionsForApproval(SaccoTransfers);
        end;
    end;

    local procedure FnCheckIfInternalTransfersTransactionsApprovalsWorkflowEnabled(var SaccoTransfers: Record "Direct Voucher Header"): Boolean;
    begin
        if not IsInternalTransfersTransactionsApprovalsWorkflowEnabled(SaccoTransfers) then
            Error(NoWorkflowEnabledErr);
        exit(true);
    end;
    //.
    procedure CancelInternalTransfersTransactionsRequestForApproval(InternalTransfersTransactions: Code[40]; var DirectVoucher: Record "Direct Voucher Header")
    begin
        FnOnCancelInternalTransfersTransactionsApprovalRequest(DirectVoucher);
    end;

    local procedure IsInternalTransfersTransactionsApprovalsWorkflowEnabled(var InternalTransfersTransactions: Record "Direct Voucher Header"): Boolean
    begin
        exit(WorkflowManagement.CanExecuteWorkflow(InternalTransfersTransactions, Psalmkitswfevents.RunWorkflowOnSendInternalTransfersTransactionsForApprovalCode));
    end;

    [IntegrationEvent(false, false)]

    procedure FnOnSendInternalTransfersTransactionsForApproval(var InternalTransfersTransactions: Record "Direct Voucher Header")
    begin
    end;

    [IntegrationEvent(false, false)]

    procedure FnOnCancelInternalTransfersTransactionsApprovalRequest(var InternalTransfersTransactions: Record "Direct Voucher Header")
    begin
    end;
}