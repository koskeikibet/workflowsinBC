codeunit 50100 "DirectVoucherPosting"
{
    procedure Post(var Header: Record "Direct Voucher Header")
    var
        GL: Record "G/L Entry";
        Line: Record "Direct Voucher Line";
        PostedAmount: Decimal;
    begin
        // Validate posting eligibility
        if Header.Status = Header.Status::Posted then
            Error('This Direct Voucher has already been posted.');

        if Header.Status <> Header.Status::Approved then
            Error('Only vouchers with status "Approved" can be posted.');

        // Fetch all lines for this voucher
        Line.SetRange("Document No.", Header."No.");
        if not Line.FindSet() then
            Error('No lines found to post for voucher %1.', Header."No.");

        // Simulate posting G/L entries for each line
        repeat
            Message('Posting Amount %1 to G/L Account %2',
                Line.Amount,
                Line."G/L Account No.");

            // Future: Insert G/L Entries or Journal Lines here
            PostedAmount += Line.Amount;

        until Line.Next() = 0;

        // Update header to Posted
        Header.Status := Header.Status::Posted;
        // Optional: Set PostedDate/Time fields if available
        // Header."Posted DateTime" := CurrentDateTime;
        Header.Modify();

        Commit(); // Optional: Commit changes after successful posting

        Message('Voucher %1 posted successfully. Total amount: %2',
            Header."No.", PostedAmount);
    end;
}
