codeunit 50102 "Fee Structure Mgt"
{
    var
        NoLinesErr: Label 'Add at least one fee line before approving.';
        ZeroAmountErr: Label 'Every fee line must have an amount above zero before approving.';

    procedure Approve(var FeeHeader: Record "Fee Structure Header")
    var
        FeeLine: Record "Fee Structure Line";
    begin
        FeeHeader.TestField(Status, FeeHeader.Status::Draft);

        FeeLine.SetRange("Programme Code", FeeHeader."Programme Code");
        FeeLine.SetRange("Academic Year Code", FeeHeader."Academic Year Code");
        if FeeLine.IsEmpty() then
            Error(NoLinesErr);

        FeeLine.SetFilter(Amount, '<=0');
        if not FeeLine.IsEmpty() then
            Error(ZeroAmountErr);

        FeeHeader.Status := FeeHeader.Status::Approved;
        FeeHeader."Approved By" := CopyStr(UserId(), 1, MaxStrLen(FeeHeader."Approved By"));
        FeeHeader."Approved On" := CurrentDateTime();
        FeeHeader.Modify(true);
    end;

    procedure Reopen(var FeeHeader: Record "Fee Structure Header")
    begin
        FeeHeader.TestField(Status, FeeHeader.Status::Approved);
        FeeHeader.Status := FeeHeader.Status::Draft;
        FeeHeader."Approved By" := '';
        FeeHeader."Approved On" := 0DT;
        FeeHeader.Modify(true);
    end;
}