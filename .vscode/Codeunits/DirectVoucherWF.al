codeunit 50125 "Direct Voucher Workflow Mgmt"
{
    SingleInstance = true; // Ensure this codeunit behaves like a service object (shared instance)

    // Check if workflow is enabled for the current Direct Voucher record
    procedure CheckDirectVoucherWorkflowEnabled(var RecRef: RecordRef): Boolean
    begin
        // Throws error if no active workflow can be executed for the given record and event code
        if not WorkflowMgt.CanExecuteWorkflow(RecRef, GetWorkflowCode(RUNWORKFLOWONSENDFORAPPROVALCODE, RecRef)) then
            Error(NoWorkflowEnabledErr);
        exit(true);
    end;

    // Dynamically generate a unique workflow code based on record name
    procedure GetWorkflowCode(WorkflowCode: Code[128]; RecRef: RecordRef): Code[128]
    begin
        exit(DelChr(StrSubstNo(WorkflowCode, RecRef.Name), '=', ' ')); // Replace any '=' chars
    end;

    // === Declare Integration Events (used to raise workflow triggers from UI/actions) ===

    // Event to raise when the document is sent for approval
    [IntegrationEvent(false, false)]
    procedure OnSendDirectVoucherForApproval(var RecRef: RecordRef)
    begin
    end;

    // Event to raise when the approval request is canceled
    [IntegrationEvent(false, false)]
    procedure OnCancelDirectVoucherApproval(var RecRef: RecordRef)
    begin
    end;

    // === Register custom workflow events into BC’s workflow engine ===

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", 'OnAddWorkflowEventsToLibrary', '', false, false)]
    local procedure OnAddWorkflowEventsToLibrary()
    var
        RecRef: RecordRef;
    begin
        // Open Direct Voucher table context
        RecRef.Open(Database::"Direct Voucher Header");

        // Register the "Send for Approval" event
        WorkflowEventHandling.AddEventToLibrary(
            GetWorkflowCode(RUNWORKFLOWONSENDFORAPPROVALCODE, RecRef),
            Database::"Direct Voucher Header",
            GetWorkflowEventDesc(WorkflowSendForApprovalEventDescTxt, RecRef),
            0, false);

        // Register the "Cancel Approval" event
        WorkflowEventHandling.AddEventToLibrary(
            GetWorkflowCode(RUNWORKFLOWONCANCELFORAPPROVALCODE, RecRef),
            Database::"Direct Voucher Header",
            GetWorkflowEventDesc(WorkflowCancelForApprovalEventDescTxt, RecRef),
            0, false);
    end;

    // === Subscriptions to Integration Events ===

    // Handle "Send for Approval" logic by triggering workflow engine
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Direct Voucher Workflow Mgmt", 'OnSendDirectVoucherForApproval', '', false, false)]
    local procedure RunWorkflowOnSendDirectVoucherForApproval(var RecRef: RecordRef)
    begin
        WorkflowMgt.HandleEvent(GetWorkflowCode(RUNWORKFLOWONSENDFORAPPROVALCODE, RecRef), RecRef);
    end;

    // Handle "Cancel Approval" logic by triggering workflow engine
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Direct Voucher Workflow Mgmt", 'OnCancelDirectVoucherApproval', '', false, false)]
    local procedure RunWorkflowOnCancelDirectVoucherApproval(var RecRef: RecordRef)
    begin
        WorkflowMgt.HandleEvent(GetWorkflowCode(RUNWORKFLOWONCANCELFORAPPROVALCODE, RecRef), RecRef);
    end;

    // Utility to return a formatted workflow event description
    procedure GetWorkflowEventDesc(WorkflowEventDesc: Text; RecRef: RecordRef): Text
    begin
        exit(StrSubstNo(WorkflowEventDesc, RecRef.Name));
    end;

    // === Response Handling ===

    // Handle system "Open Document" response → Set status to Open
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnOpenDocument', '', false, false)]
    local procedure OnOpenDocument(RecRef: RecordRef; var Handled: Boolean)
    var
        DirectVoucher: Record "Direct Voucher Header";
    begin
        if RecRef.Number = Database::"Direct Voucher Header" then begin
            RecRef.SetTable(DirectVoucher);
            DirectVoucher.Validate(Status, DirectVoucher.Status::Open); // Set status
            DirectVoucher.Modify(true); // Save changes
            Handled := true; // Mark system response as handled
        end;
    end;

    // Set status to Open when system marks document as Pending Approval
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnSetStatusToPendingApproval', '', false, false)]
    local procedure OnSetStatusToPendingApproval(RecRef: RecordRef; var Variant: Variant; var IsHandled: Boolean)
    var
        DirectVoucher: Record "Direct Voucher Header";
    begin
        if RecRef.Number = Database::"Direct Voucher Header" then begin
            RecRef.SetTable(DirectVoucher);
            DirectVoucher.Validate(Status, DirectVoucher.Status::PendingApproval);
            DirectVoucher.Modify(true);
            IsHandled := true;
        end;
    end;

    // Populate Approval Entry with Direct Voucher data
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnPopulateApprovalEntryArgument', '', false, false)]
    local procedure OnPopulateApprovalEntryArgument(var RecRef: RecordRef; var ApprovalEntryArgument: Record "Approval Entry"; WorkflowStepInstance: Record "Workflow Step Instance")
    var
        DirectVoucher: Record "Direct Voucher Header";
    begin
        if RecRef.Number = Database::"Direct Voucher Header" then begin
            RecRef.SetTable(DirectVoucher);
            ApprovalEntryArgument."Document No." := DirectVoucher."No."; // Link approval entry
            ApprovalEntryArgument."Document Type" := ApprovalEntryArgument."Document Type"::Payment; // Optional: based on your logic
        end;
    end;

    // System response to "Release Document" → Set status to Approved
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnReleaseDocument', '', true, true)]
    local procedure OnReleaseDocument(RecRef: RecordRef; var Handled: Boolean)
    var
        DirectVoucher: Record "Direct Voucher Header";
    begin
        if RecRef.Number = Database::"Direct Voucher Header" then begin
            RecRef.SetTable(DirectVoucher);
            DirectVoucher.Validate(Status, DirectVoucher.Status::Approved); // Set to Approved
            DirectVoucher.Modify(true);
            Handled := true;
        end;
    end;

    // When approval is rejected → Set status to Rejected
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnRejectApprovalRequest', '', false, false)]
    local procedure OnRejectApprovalRequest(var ApprovalEntry: Record "Approval Entry")
    var
        DirectVoucher: Record "Direct Voucher Header";
    begin
        if ApprovalEntry."Table ID" = Database::"Direct Voucher Header" then
            if DirectVoucher.Get(ApprovalEntry."Document No.") then begin
                DirectVoucher.Validate(Status, DirectVoucher.Status::Rejected); // Set status to Rejected
                DirectVoucher.Modify(true);
            end;
    end;

    // === Variables ===

    var
        WorkflowMgt: Codeunit "Workflow Management"; // Core engine for triggering events and flows
        WorkflowEventHandling: Codeunit "Workflow Event Handling"; // Used to register events in the system

        // Template labels for generating workflow codes
        RUNWORKFLOWONSENDFORAPPROVALCODE: Label 'RUNWORKFLOWONSEND%1FORAPPROVAL', Locked = true;
        RUNWORKFLOWONCANCELFORAPPROVALCODE: Label 'RUNWORKFLOWONCANCEL%1FORAPPROVAL', Locked = true;

        // Error message if no workflow is found
        NoWorkflowEnabledErr: Label 'No approval workflow for Direct Voucher is enabled.';

        // Labels for event descriptions (used in workflow config UI)
        WorkflowSendForApprovalEventDescTxt: Label 'Approval of %1 is requested.', Locked = true;
        WorkflowCancelForApprovalEventDescTxt: Label 'Approval of %1 is canceled.', Locked = true;
}
