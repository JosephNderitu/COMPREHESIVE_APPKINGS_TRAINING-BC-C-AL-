using Microsoft.Sales.Document;
using Microsoft.Sales.History;

codeunit 50104 "Student Fee Mgt"
{
    var
        NoStructureErr: Label 'There is no fee structure for programme %1 in academic year %2.';
        NotApprovedErr: Label 'The fee structure for programme %1 in academic year %2 is not approved yet.';
        NoApplicableLinesErr: Label 'The fee structure has no fees that apply to this student.';
        DocumentExistsErr: Label 'Student %1 already has a fee %2 (%3) for academic year %4.';
        PostedExistsErr: Label 'Student %1 has already been invoiced for academic year %2 (invoice %3).';

    procedure CreateFeeQuote(var Student: Record Student; AcademicYearCode: Code[10]): Code[20]
    var
        FeeHeader: Record "Fee Structure Header";
        FeeLine: Record "Fee Structure Line";
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        LineNo: Integer;
    begin
        Student.TestField("Customer No.");
        Student.TestField("Programme Code");
        CheckNoExistingDocument(Student."No.", AcademicYearCode);

        if not FeeHeader.Get(Student."Programme Code", AcademicYearCode) then
            Error(NoStructureErr, Student."Programme Code", AcademicYearCode);
        if FeeHeader.Status <> FeeHeader.Status::Approved then
            Error(NotApprovedErr, Student."Programme Code", AcademicYearCode);

        FeeLine.SetRange("Programme Code", FeeHeader."Programme Code");
        FeeLine.SetRange("Academic Year Code", FeeHeader."Academic Year Code");
        if not HasApplicableLine(FeeLine, Student) then
            Error(NoApplicableLinesErr);

        SalesHeader.Init();
        SalesHeader."Document Type" := SalesHeader."Document Type"::Quote;
        SalesHeader.Insert(true);
        SalesHeader.Validate("Sell-to Customer No.", Student."Customer No.");
        SalesHeader."Student No." := Student."No.";
        SalesHeader."Academic Year Code" := AcademicYearCode;
        SalesHeader."Programme Code" := Student."Programme Code";
        SalesHeader.Modify(true);

        FeeLine.FindSet();
        repeat
            if Applies(FeeLine, Student) then begin
                LineNo += 10000;
                SalesLine.Init();
                SalesLine."Document Type" := SalesHeader."Document Type";
                SalesLine."Document No." := SalesHeader."No.";
                SalesLine."Line No." := LineNo;
                SalesLine.Insert(true);
                SalesLine.Validate(Type, SalesLine.Type::Item);
                SalesLine.Validate("No.", FeeLine."Item No.");
                SalesLine.Validate(Quantity, 1);
                SalesLine.Validate("Unit Price", FeeLine.Amount);
                SalesLine.Description := FeeLine.Description;
                SalesLine.Modify(true);
            end;
        until FeeLine.Next() = 0;

        exit(SalesHeader."No.");
    end;

    local procedure Applies(FeeLine: Record "Fee Structure Line"; Student: Record Student): Boolean
    begin
        if FeeLine."Applies To" = FeeLine."Applies To"::All then
            exit(true);
        exit(Student."Hostel Resident");
    end;

    local procedure HasApplicableLine(var FeeLine: Record "Fee Structure Line"; Student: Record Student): Boolean
    begin
        if not FeeLine.FindSet() then
            exit(false);
        repeat
            if Applies(FeeLine, Student) then
                exit(true);
        until FeeLine.Next() = 0;
        exit(false);
    end;

    local procedure CheckNoExistingDocument(StudentNo: Code[20]; AcademicYearCode: Code[10])
    var
        SalesHeader: Record "Sales Header";
        SalesInvHeader: Record "Sales Invoice Header";
    begin
        SalesHeader.SetRange("Student No.", StudentNo);
        SalesHeader.SetRange("Academic Year Code", AcademicYearCode);
        if SalesHeader.FindFirst() then
            Error(DocumentExistsErr, StudentNo, Format(SalesHeader."Document Type"), SalesHeader."No.", AcademicYearCode);

        SalesInvHeader.SetRange("Student No.", StudentNo);
        SalesInvHeader.SetRange("Academic Year Code", AcademicYearCode);
        if SalesInvHeader.FindFirst() then
            Error(PostedExistsErr, StudentNo, AcademicYearCode, SalesInvHeader."No.");
    end;
}