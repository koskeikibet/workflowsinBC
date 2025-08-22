codeunit 50103 "Custom Workflow Events"
{

    trigger OnRun()
    begin
        AddEventsToLib();
    end;

    var
        WFHandler: Codeunit "Workflow Event Handling";
        WorkflowManagement: Codeunit "Workflow Management";
        WFEventHandler: Codeunit "Workflow Event Handling";
        SurestepWFEvents: Codeunit "Custom Workflow Events";
        WFResponseHandler: Codeunit "Workflow Response Handling";

    procedure AddEventsToLib()
    begin

        //---------------------------------------------1. Approval Events--------------------------------------------------------------
        //"Sacco Transfers"
        WFHandler.AddEventToLibrary(RunWorkflowOnSendInternalTransfersTransactionsForApprovalCode,
                            Database::"Direct Voucher Header", 'Approval of Direct Voucher Card is Requested.', 0, false);
        WFHandler.AddEventToLibrary(RunWorkflowOnCancelInternalTransfersTransactionsApprovalRequestCode,
                                    Database::"Direct Voucher Header", 'An Approval request for  Direct Voucher Card is canceled.', 0, false);
        //-------------------------------------------End Approval Events-------------------------------------------------------------

        //-------------------------------------------End Approval Events-------------------------------------------------------------
    end;


    procedure AddEventsPredecessor()
    begin
        //--------1.Approval,Rejection,Delegation Predecessors----------------------

        //13. Sacco Transfers
        WFHandler.AddEventPredecessor(WFHandler.RunWorkflowOnApproveApprovalRequestCode, RunWorkflowOnSendInternalTransfersTransactionsForApprovalCode);

        WFHandler.AddEventPredecessor(WFHandler.RunWorkflowOnRejectApprovalRequestCode, RunWorkflowOnSendInternalTransfersTransactionsForApprovalCode);

        WFHandler.AddEventPredecessor(WFHandler.RunWorkflowOnDelegateApprovalRequestCode, RunWorkflowOnSendInternalTransfersTransactionsForApprovalCode);

        //---------------------------------------End Approval,Rejection,Delegation Predecessors---------------------------------------------

    end;

    //15)Sacco Transfers
    procedure RunWorkflowOnSendInternalTransfersTransactionsForApprovalCode(): Code[128]//
    begin
        exit(UpperCase('RunWorkflowOnSendInternalTransfersTransactionsForApproval'));
    end;


    procedure RunWorkflowOnCancelInternalTransfersTransactionsApprovalRequestCode(): Code[128]
    begin
        exit(UpperCase('RunWorkflowOnCancelInternalTransfersTransactionsApprovalRequest'));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::SwizzsoftApprovalsCodeUnit, 'FnOnSendInternalTransfersTransactionsForApproval', '', false, false)]

    procedure RunWorkflowOnSendInternalTransfersTransactionsForApproval(var InternalTransfersTransactions: Record "Direct Voucher Header")
    begin
        WorkflowManagement.HandleEvent(RunWorkflowOnSendInternalTransfersTransactionsForApprovalCode, InternalTransfersTransactions);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::SwizzsoftApprovalsCodeUnit, 'FnOnCancelInternalTransfersTransactionsApprovalRequest', '', false, false)]

    procedure RunWorkflowOnCancelInternalTransfersTransactionsApprovalRequest(var InternalTransfersTransactions: Record "Direct Voucher Header")
    begin
        WorkflowManagement.HandleEvent(RunWorkflowOnCancelInternalTransfersTransactionsApprovalRequestCode, InternalTransfersTransactions);
    end;

}
