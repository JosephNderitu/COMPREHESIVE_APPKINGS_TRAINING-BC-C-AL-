codeunit 50105 "Grading Mgt"
{
    var
        NoBandErr: Label 'The grade scale has no band that covers a mark of %1. Add a band starting at 0 in Grade Bands.';
        LockedErr: Label 'This result can no longer be edited. Marks can only be changed while the result is provisional.';
        NotLecturerErr: Label 'Only the lecturer allocated to %1 for academic year %2 can enter or submit marks for it.';
        NotRegistrarErr: Label 'Only a registrar can approve or reject results.';
        SelfApprovalErr: Label 'You submitted these results yourself. A different registrar must approve them.';
        NoCreditHoursErr: Label 'Course %1 has no credit hours, so its result cannot be approved.';
        SuppNotAllowedErr: Label 'A supplementary mark can only be entered for a unit that was finalised as failed and has not had a supplementary yet.';

    // ---------- who is who
    procedure IsRegistrar(): Boolean
    var
        Staff: Record "University Staff";
    begin
        if not Staff.Get(UserId()) then
            exit(false);
        exit(Staff."Is Registrar");
    end;

    procedure IsLecturer(): Boolean
    var
        Staff: Record "University Staff";
    begin
        if not Staff.Get(UserId()) then
            exit(false);
        exit(Staff."Is Lecturer");
    end;

    local procedure CheckLecturer(Line: Record StudentCourseTable)
    var
        Allocation: Record "Course Allocation";
    begin
        if IsLecturer() then
            if Allocation.Get(Line."Academic Year", Line."Course Code", CopyStr(UserId(), 1, MaxStrLen(Allocation."Lecturer ID"))) then
                exit;
        Error(NotLecturerErr, Line."Course Code", Line."Academic Year");
    end;

    local procedure CheckRegistrar()
    begin
        if not IsRegistrar() then
            Error(NotRegistrarErr);
    end;

    // ---------- marks
    procedure ApplyMark(var Line: Record StudentCourseTable)
    var
        Band: Record "Grade Band";
    begin
        if not (Line."Result Status" in [Line."Result Status"::"Not Marked", Line."Result Status"::Provisional]) then
            Error(LockedErr);
        Line.TestField("Enrollment Status", Line."Enrollment Status"::Enrolled);
        CheckLecturer(Line);

        if not GetBand(Line.Mark, Band) then
            Error(NoBandErr, Line.Mark);

        Line.Grade := Band.Grade;
        Line."Grade Points" := Band."Grade Points";
        Line.Passed := Band.Passed;
        Line."Result Status" := Line."Result Status"::Provisional;
    end;

    procedure ApplySupplementaryMark(var Line: Record StudentCourseTable)
    var
        Band: Record "Grade Band";
    begin
        case Line."Result Status" of
            Line."Result Status"::Final:
                if Line.Passed or Line."Supplementary Taken" then
                    Error(SuppNotAllowedErr);
            Line."Result Status"::Supplementary:
                ;
            else
                Error(SuppNotAllowedErr);
        end;
        CheckLecturer(Line);

        if not GetBand(EffectiveSupplementaryMark(Line."Supplementary Mark"), Band) then
            Error(NoBandErr, Line."Supplementary Mark");

        Line."Supplementary Grade" := Band.Grade;
        Line."Result Status" := Line."Result Status"::Supplementary;
    end;

    procedure GetBand(Mark: Decimal; var Band: Record "Grade Band"): Boolean
    begin
        Band.Reset();
        Band.SetFilter("Min Mark", '<=%1', Mark);
        exit(Band.FindLast());
    end;

    local procedure EffectiveSupplementaryMark(Mark: Decimal): Decimal
    var
        UniSetup: Record "University Setup";
    begin
        UniSetup.Get();
        if (UniSetup."Supplementary Cap Mark" > 0) and (Mark > UniSetup."Supplementary Cap Mark") then
            exit(UniSetup."Supplementary Cap Mark");
        exit(Mark);
    end;

    // ---------- workflow
    procedure SendForApproval(var Line: Record StudentCourseTable)
    begin
        case Line."Result Status" of
            Line."Result Status"::Provisional:
                begin
                    CheckLecturer(Line);
                    Line."Result Status" := Line."Result Status"::"Pending Approval";
                end;
            Line."Result Status"::Supplementary:
                begin
                    CheckLecturer(Line);
                    Line."Result Status" := Line."Result Status"::"Supplementary Pending";
                end;
            else
                exit;
        end;
        Line."Submitted By" := CopyStr(UserId(), 1, MaxStrLen(Line."Submitted By"));
        Line.Modify(true);
    end;

    procedure Approve(var Line: Record StudentCourseTable)
    var
        Course: Record CourseTable;
        Band: Record "Grade Band";
        UniSetup: Record "University Setup";
    begin
        if not (Line."Result Status" in [Line."Result Status"::"Pending Approval", Line."Result Status"::"Supplementary Pending"]) then
            exit;

        CheckRegistrar();
        UniSetup.Get();
        if (not UniSetup."Allow Self Approval") and (Line."Submitted By" = CopyStr(UserId(), 1, MaxStrLen(Line."Submitted By"))) then
            Error(SelfApprovalErr);

        if Line."Result Status" = Line."Result Status"::"Pending Approval" then begin
            Course.Get(Line."Course Code");
            if Course."Credit Hours" = 0 then
                Error(NoCreditHoursErr, Line."Course Code");
            Line."Credit Hours" := Course."Credit Hours";
            Line."Quality Points" := Line."Grade Points" * Line."Credit Hours";
            Line."Enrollment Status" := Line."Enrollment Status"::Completed;
        end else begin
            GetBand(EffectiveSupplementaryMark(Line."Supplementary Mark"), Band);
            Line."Original Grade" := Line.Grade;
            Line.Grade := Band.Grade;
            Line."Grade Points" := Band."Grade Points";
            Line.Passed := Band.Passed;
            Line."Quality Points" := Line."Grade Points" * Line."Credit Hours";
            Line."Supplementary Taken" := true;
        end;

        Line."Result Status" := Line."Result Status"::Final;
        Line."Finalised By" := CopyStr(UserId(), 1, MaxStrLen(Line."Finalised By"));
        Line."Finalised On" := CurrentDateTime();
        Line.Modify(true);
    end;

    procedure Reject(var Line: Record StudentCourseTable)
    begin
        CheckRegistrar();
        case Line."Result Status" of
            Line."Result Status"::"Pending Approval":
                Line."Result Status" := Line."Result Status"::Provisional;
            Line."Result Status"::"Supplementary Pending":
                Line."Result Status" := Line."Result Status"::Supplementary;
            else
                exit;
        end;
        Line."Submitted By" := '';
        Line.Modify(true);
    end;

    procedure SendSelected(var Line: Record StudentCourseTable): Integer
    var
        Done: Integer;
    begin
        if Line.FindSet() then
            repeat
                if Line."Result Status" in [Line."Result Status"::Provisional, Line."Result Status"::Supplementary] then begin
                    SendForApproval(Line);
                    Done += 1;
                end;
            until Line.Next() = 0;
        exit(Done);
    end;

    procedure ApproveSelected(var Line: Record StudentCourseTable): Integer
    var
        Done: Integer;
    begin
        if Line.FindSet() then
            repeat
                if Line."Result Status" in [Line."Result Status"::"Pending Approval", Line."Result Status"::"Supplementary Pending"] then begin
                    Approve(Line);
                    Done += 1;
                end;
            until Line.Next() = 0;
        exit(Done);
    end;

    procedure RejectSelected(var Line: Record StudentCourseTable): Integer
    var
        Done: Integer;
    begin
        if Line.FindSet() then
            repeat
                if Line."Result Status" in [Line."Result Status"::"Pending Approval", Line."Result Status"::"Supplementary Pending"] then begin
                    Reject(Line);
                    Done += 1;
                end;
            until Line.Next() = 0;
        exit(Done);
    end;

    // ---------- GPA
    procedure CalcGpa(Student: Record Student): Decimal
    begin
        Student.CalcFields("Credits Attempted", "Quality Points Total");
        if Student."Credits Attempted" = 0 then
            exit(0);
        exit(Round(Student."Quality Points Total" / Student."Credits Attempted", 0.01));
    end;
}