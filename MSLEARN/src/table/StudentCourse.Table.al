table 50103 StudentCourseTable
{
    Caption = 'Student Course';
    DataClassification = CustomerContent;
    LookupPageId = StudentCourseList;
    DrillDownPageId = StudentCourseList;

    fields
    {
        field(1; "Student No."; Code[20])
        {
            Caption = 'Student No.';
            NotBlank = true;
            TableRelation = Student;
        }
        field(2; "Course Code"; Code[20])
        {
            Caption = 'Course Code';
            NotBlank = true;
            TableRelation = CourseTable;
        }
        field(3; "Academic Year"; Code[10])
        {
            Caption = 'Academic Year';
            NotBlank = true;
        }
        field(4; "Course Title"; Text[100])
        {
            Caption = 'Course Title';
            FieldClass = FlowField;
            CalcFormula = lookup(CourseTable.Title where(Code = field("Course Code")));
            Editable = false;
        }
        field(5; "Enrollment Status"; Enum EnrollmentStatusEnum)
        {
            Caption = 'Enrollment Status';
        }
        field(6; "Enrollment Date"; Date)
        {
            Caption = 'Enrollment Date';
        }
        field(7; Mark; Decimal)
        {
            Caption = 'Mark';
            DecimalPlaces = 0 : 2;
            MinValue = 0;
            MaxValue = 100;

            trigger OnValidate()
            var
                GradingMgt: Codeunit "Grading Mgt";
            begin
                GradingMgt.ApplyMark(Rec);
            end;
        }
        field(8; Grade; Code[10])
        {
            Caption = 'Grade';
            Editable = false;
        }
        field(9; "Grade Points"; Decimal)
        {
            Caption = 'Grade Points';
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(10; Passed; Boolean)
        {
            Caption = 'Pass';
            Editable = false;
        }
        field(11; "Result Status"; Enum "Student Result Status")
        {
            Caption = 'Result Status';
            Editable = false;
        }
        field(12; "Credit Hours"; Integer)
        {
            Caption = 'Credit Hours';
            Editable = false;
        }
        field(13; "Quality Points"; Decimal)
        {
            Caption = 'Quality Points';
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(14; "Finalised By"; Code[50])
        {
            Caption = 'Finalised By';
            Editable = false;
        }
        field(15; "Finalised On"; DateTime)
        {
            Caption = 'Finalised On';
            Editable = false;
        }
        field(16; "Supplementary Mark"; Decimal)
        {
            Caption = 'Supplementary Mark';
            DecimalPlaces = 0 : 2;
            MinValue = 0;
            MaxValue = 100;

            trigger OnValidate()
            var
                GradingMgt: Codeunit "Grading Mgt";
            begin
                GradingMgt.ApplySupplementaryMark(Rec);
            end;
        }
        field(17; "Supplementary Grade"; Code[10])
        {
            Caption = 'Supplementary Grade';
            Editable = false;
        }
        field(18; "Supplementary Taken"; Boolean)
        {
            Caption = 'Supplementary Taken';
            Editable = false;
        }
        field(19; "Original Grade"; Code[10])
        {
            Caption = 'Original Grade';
            Editable = false;
        }
        field(20; "Submitted By"; Code[50])
        {
            Caption = 'Submitted By';
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Student No.", "Course Code", "Academic Year")
        {
            Clustered = true;
        }
        Key(CourseKey; "Course Code", "Academic Year")
        {

        }
    }
    var
        StudentStatusErr: Label 'Student %1 is %2 and cannot be enrolled in new courses.';
        CourseBlockedErr: Label 'Course %1 is blocked and is closed to new enrolments.';

    trigger OnInsert()
    begin
        if "Enrollment Date" = 0D then begin
            "Enrollment Date" := WorkDate();
        end;
    end;

    local procedure CheckEnrolMentRules()
    var
        Student: Record Student;
        Course: Record CourseTable;
    begin
        Student.Get("Student No.");
        if Student.Status in [Student.Status::Suspended, Student.Status::Graduated] then begin
            Error(StudentStatusErr, "Student No.", Student.Status);
        end;

        Course.Get("Course Code");
        if Course.Blocked then begin
            Error(CourseBlockedErr, "Course Code");
        end;
    end;

}