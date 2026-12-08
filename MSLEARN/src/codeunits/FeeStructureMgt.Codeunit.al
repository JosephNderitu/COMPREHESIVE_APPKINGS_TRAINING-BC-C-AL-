using Microsoft.Sales.Document;
using Microsoft.Sales.History;
codeunit 50102 "Fee Structure Mgt"
{
    var
        NoLinesErr: Label 'Add at least one fee line before approving.';
        ZeroAmountErr: Label 'Every fee line must have an amount above zero before approving.';
        DocumentsExistErr: Label 'Fee documents already exist for this programme and academic year. A quoted structure cannot be reopened.';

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
    var
        SalesHeader: Record "Sales Header";
        SalesInvHeader: Record "Sales Invoice Header";
    begin
        FeeHeader.TestField(Status, FeeHeader.Status::Approved);

        SalesHeader.SetRange("Programme Code", FeeHeader."Programme Code");
        SalesHeader.SetRange("Academic Year Code", FeeHeader."Academic Year Code");
        if not SalesHeader.IsEmpty() then
            Error(DocumentsExistErr);

        SalesInvHeader.SetRange("Programme Code", FeeHeader."Programme Code");
        SalesInvHeader.SetRange("Academic Year Code", FeeHeader."Academic Year Code");
        if not SalesInvHeader.IsEmpty() then
            Error(DocumentsExistErr);

        FeeHeader.Status := FeeHeader.Status::Draft;
        FeeHeader."Approved By" := '';
        FeeHeader."Approved On" := 0DT;
        FeeHeader.Modify(true);
    end;
}